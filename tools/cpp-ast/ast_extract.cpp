// T1 AST extractor using Clang's C++ AST API.  Invoked by extract.py with the
// source path, output JSON path, and clang flags.  Only declarations whose
// source location is in the main file are emitted.
#include <clang/AST/ASTConsumer.h>
#include <clang/AST/RecursiveASTVisitor.h>
#include <clang/Frontend/CompilerInstance.h>
#include <clang/Frontend/FrontendAction.h>
#include <clang/Tooling/CompilationDatabase.h>
#include <clang/Tooling/Tooling.h>
#include <clang/Basic/SourceManager.h>
#include <llvm/Support/raw_ostream.h>
#include <algorithm>
#include <fstream>
#include <set>
#include <sstream>
#include <string>
#include <vector>

using namespace clang;

static std::string esc(const std::string &s) {
    std::string o;
    for (unsigned char c : s) {
        switch (c) {
            case '"': o += "\\\""; break;
            case '\\': o += "\\\\"; break;
            case '\n': o += "\\n"; break;
            case '\r': o += "\\r"; break;
            case '\t': o += "\\t"; break;
            default:
                if (c < 0x20) { char b[8]; snprintf(b, sizeof(b), "\\u%04x", c); o += b; }
                else o += (char)c;
        }
    }
    return o;
}

struct CallCollector : RecursiveASTVisitor<CallCollector> {
    std::set<std::string> calls;
    bool VisitDeclRefExpr(DeclRefExpr *e) {
        const ValueDecl *d = e->getDecl();
        if (!d) return true;
        if (!d->getDeclName().isIdentifier()) return true;
        if (isa<FunctionDecl>(d) || isa<CXXMethodDecl>(d)) {
            if (!d->getName().empty()) calls.insert(d->getNameAsString());
        }
        return true;
    }
};

static std::string calls_json(const Decl *d) {
    CallCollector c;
    c.TraverseDecl(const_cast<Decl *>(d));
    std::ostringstream os;
    os << "[";
    bool first = true;
    for (const auto &s : c.calls) {
        if (!first) os << ", ";
        first = false;
        os << "\"" << esc(s) << "\"";
    }
    os << "]";
    return os.str();
}

static std::string values_json(const Expr *e) {
    std::vector<std::string> vals;
    std::function<void(const Expr *)> rec = [&](const Expr *x) {
        if (!x) return;
        if (auto *il = dyn_cast<IntegerLiteral>(x)) {
            llvm::SmallString<32> s; il->getValue().toString(s, 10, true); vals.push_back(std::string(s.str()));
            return;
        }
        if (auto *cl = dyn_cast<CharacterLiteral>(x)) { vals.push_back(std::to_string(cl->getValue())); return; }
        if (auto *bl = dyn_cast<CXXBoolLiteralExpr>(x)) { vals.push_back(bl->getValue() ? "1" : "0"); return; }
        if (auto *ce = dyn_cast<ConstantExpr>(x)) { rec(ce->getSubExpr()); return; }
        if (auto *dr = dyn_cast<DeclRefExpr>(x)) {
            if (auto *ec = dyn_cast<EnumConstantDecl>(dr->getDecl())) {
                vals.push_back(std::to_string(ec->getInitVal().getSExtValue()));
                return;
            }
        }
        if (auto *ile = dyn_cast<InitListExpr>(x)) {
            for (unsigned i = 0; i < ile->getNumInits(); i++) rec(ile->getInit(i));
            return;
        }
        if (auto *uce = dyn_cast<UnaryOperator>(x)) {
            if (uce->getOpcode() == UO_Minus) {
                std::vector<std::string> before = vals;
                rec(uce->getSubExpr());
                if (vals.size() == before.size() + 1) {
                    vals.back() = "-" + vals.back();
                }
            }
            return;
        }
        for (const Stmt *s : x->children()) if (auto *ex = dyn_cast_or_null<Expr>(s)) rec(ex);
    };
    rec(e);
    std::ostringstream os;
    os << "[";
    for (size_t i = 0; i < vals.size(); i++) { if (i) os << ", "; os << "\"" << esc(vals[i]) << "\""; }
    os << "]";
    return os.str();
}

class Extractor : public RecursiveASTVisitor<Extractor> {
public:
    SourceManager &SM;
    std::string out;
    std::vector<std::string> types, enums, constants, functions;
    Extractor(SourceManager &sm) : SM(sm) {}

    bool in_main(const Decl *d) {
        SourceLocation loc = SM.getExpansionLoc(d->getLocation());
        if (loc.isInvalid()) return false;
        return SM.getFileID(loc) == SM.getMainFileID();
    }

    bool VisitTranslationUnitDecl(TranslationUnitDecl *tu) {
        for (auto *d : tu->decls()) {
            if (!in_main(d)) continue;
            if (auto *rd = dyn_cast<CXXRecordDecl>(d)) visit_record(rd);
            else if (auto *ed = dyn_cast<EnumDecl>(d)) visit_enum(ed);
            else if (auto *fd = dyn_cast<FunctionDecl>(d)) visit_func(fd);
            else if (auto *vd = dyn_cast<VarDecl>(d)) visit_var(vd);
        }
        return true;
    }

    void visit_record(CXXRecordDecl *rd) {
        if (!rd->isCompleteDefinition() || !rd->getDeclName().isIdentifier() || rd->getName().empty()) return;
        std::ostringstream os;
        os << "{\"kind\":\"" << (rd->isStruct() ? "CXXRecordDecl" : "CXXRecordDecl") << "\",\"name\":\"" << esc(rd->getNameAsString()) << "\",\"file\":null,\"line\":" << SM.getSpellingLineNumber(rd->getLocation()) << ",\"tag\":\"" << (rd->isStruct() ? "struct" : rd->isUnion() ? "union" : "class") << "\",\"fields\":[";
        bool first = true;
        for (auto *f : rd->fields()) {
            if (!first) os << ", ";
            first = false;
            os << "{\"name\":\"" << esc(f->getNameAsString()) << "\",\"type\":\"" << esc(f->getType().getAsString()) << "\",\"bits\":" << (f->isBitField() ? "true" : "false") << "}";
        }
        os << "]";
        if (rd->getNumBases() > 0) {
            os << ",\"bases\":[";
            for (unsigned i = 0; i < rd->getNumBases(); i++) {
                if (i) os << ", ";
                os << "\"" << esc(rd->bases_begin()[i].getType().getAsString()) << "\"";
            }
            os << "]";
        }
        std::ostringstream ms;
        bool mfirst = true;
        for (auto *m : rd->methods()) {
            if (m->isImplicit() || !m->getDeclName().isIdentifier()) continue;
            if (!mfirst) ms << ", ";
            mfirst = false;
            ms << "{\"name\":\"" << esc(m->getNameAsString()) << "\",\"type\":\"" << esc(m->getType().getAsString()) << "\",\"calls\":" << calls_json(m) << "}";
        }
        if (!mfirst) os << ",\"methods\":[" << ms.str() << "]";
        os << "}";
        types.push_back(os.str());
    }

    void visit_enum(EnumDecl *ed) {
        if (!ed->getDeclName().isIdentifier() || ed->getName().empty()) return;
        std::ostringstream os;
        os << "{\"kind\":\"EnumDecl\",\"name\":\"" << esc(ed->getNameAsString()) << "\",\"file\":null,\"line\":" << SM.getSpellingLineNumber(ed->getLocation()) << ",\"underlying\":\"" << esc(ed->getIntegerType().getAsString()) << "\",\"constants\":[";
        bool first = true;
        for (auto *c : ed->enumerators()) {
            if (!first) os << ", ";
            first = false;
            os << "{\"name\":\"" << esc(c->getNameAsString()) << "\",\"value\":\"" << c->getInitVal().getSExtValue() << "\"}";
        }
        os << "]}";
        enums.push_back(os.str());
    }

    void visit_func(FunctionDecl *fd) {
        if (fd->isImplicit() || !fd->getDeclName().isIdentifier() || fd->getName().empty()) return;
        std::ostringstream os;
        os << "{\"kind\":\"FunctionDecl\",\"name\":\"" << esc(fd->getNameAsString()) << "\",\"file\":null,\"line\":" << SM.getSpellingLineNumber(fd->getLocation()) << ",\"type\":\"" << esc(fd->getType().getAsString()) << "\",\"storage\":";
        if (fd->getStorageClass() == SC_None) os << "null"; else if (fd->getStorageClass() == SC_Static) os << "\"static\""; else os << "\"extern\"";
        os << ",\"calls\":" << calls_json(fd) << "}";
        functions.push_back(os.str());
    }

    void visit_var(VarDecl *vd) {
        if (vd->isImplicit() || !vd->getDeclName().isIdentifier() || vd->getName().empty()) return;
        std::ostringstream os;
        os << "{\"kind\":\"VarDecl\",\"name\":\"" << esc(vd->getNameAsString()) << "\",\"file\":null,\"line\":" << SM.getSpellingLineNumber(vd->getLocation()) << ",\"type\":\"" << esc(vd->getType().getAsString()) << "\",\"storage\":";
        if (vd->getStorageClass() == SC_None) os << "null"; else if (vd->getStorageClass() == SC_Static) os << "\"static\""; else os << "\"extern\"";
        os << ",\"constexpr\":" << (vd->isConstexpr() ? "true" : "false");
        if (vd->hasInit()) {
            os << ",\"values\":" << values_json(vd->getInit());
        }
        os << "}";
        constants.push_back(os.str());
    }

    std::string result(const std::string &rel) {
        std::ostringstream os;
        os << "{\"file\":\"" << esc(rel) << "\",\"types\":[" << join(types) << "],\"enums\":[" << join(enums) << "],\"constants\":[" << join(constants) << "],\"functions\":[" << join(functions) << "]}\n";
        return os.str();
    }
    static std::string join(const std::vector<std::string> &v) {
        std::string o;
        for (size_t i = 0; i < v.size(); i++) { if (i) o += ", "; o += v[i]; }
        return o;
    }
};

class Consumer : public ASTConsumer {
    Extractor ex;
    std::string out_path, rel;
public:
    Consumer(SourceManager &sm, std::string op, std::string r) : ex(sm), out_path(op), rel(r) {}
    void HandleTranslationUnit(ASTContext &ctx) override {
        ex.TraverseDecl(ctx.getTranslationUnitDecl());
        std::ofstream f(out_path);
        f << ex.result(rel);
    }
};

class Action : public ASTFrontendAction {
    std::string out_path, rel;
public:
    Action(std::string op, std::string r) : out_path(op), rel(r) {}
    std::unique_ptr<ASTConsumer> CreateASTConsumer(CompilerInstance &ci, StringRef) override {
        return std::make_unique<Consumer>(ci.getSourceManager(), out_path, rel);
    }
};

int main(int argc, char **argv) {
    if (argc < 4) return 2;
    std::string src = argv[1], out = argv[2], rel = argv[3];
    std::vector<std::string> args;
    for (int i = 4; i < argc; i++) args.push_back(argv[i]);
    clang::tooling::FixedCompilationDatabase db(".", args);
    clang::tooling::ClangTool tool(db, {src});
    class Factory : public clang::tooling::FrontendActionFactory {
        std::string out_path, rel_path;
    public:
        Factory(std::string o, std::string r) : out_path(std::move(o)), rel_path(std::move(r)) {}
        std::unique_ptr<FrontendAction> create() override { return std::make_unique<Action>(out_path, rel_path); }
    };
    Factory factory(out, rel);
    return tool.run(&factory);
}
