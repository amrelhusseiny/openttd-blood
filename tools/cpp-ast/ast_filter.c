/* Stream clang -ast-dump=json and keep only top-level declarations whose
 * loc file matches argv[1].  Output nodes are separated by 0x1e (RS). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char *current_file = NULL;

static void finish_node(char *buf, size_t len, const char *target) {
    size_t head = len < 4000 ? len : 4000;
    /* Find the first "loc" object and its "file" field within head. */
    size_t i = 0;
    while (i + 5 < head) {
        if (buf[i] == '"' && strncmp(buf + i, "\"loc\"", 5) == 0) {
            size_t j = i + 5;
            while (j + 1 < head && (buf[j] == ' ' || buf[j] == '\t' || buf[j] == ':' || buf[j] == '\n' || buf[j] == '\r')) j++;
            if (j < head && buf[j] == '{') {
                size_t k = j + 1;
                int nested = 0;
                while (k + 6 < head) {
                    char c = buf[k];
                    if (c == '{') { nested++; k++; continue; }
                    if (c == '}') { if (nested == 0) break; nested--; k++; continue; }
                    if (nested == 0 && c == '"' && strncmp(buf + k, "\"file\"", 6) == 0) {
                        k += 6;
                        while (k < head && buf[k] != '"') k++;
                        if (k < head) {
                            k++;
                            size_t start = k;
                            while (k < head && buf[k] != '"') k++;
                            if (k <= head) {
                                free(current_file);
                                current_file = malloc(k - start + 1);
                                memcpy(current_file, buf + start, k - start);
                                current_file[k - start] = 0;
                            }
                        }
                        break;
                    }
                    k++;
                }
            }
            break;
        }
        i++;
    }
    if (current_file && strcmp(current_file, target) == 0) {
        fwrite(buf, 1, len, stdout);
        fputc(0x1e, stdout);
    }
}

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    const char *target = argv[1];
    char *line = NULL;
    size_t lcap = 0;
    ssize_t n;
    int depth = 0, started = 0, in_str = 0, esc = 0;
    char *buf = NULL;
    size_t len = 0, cap = 0;
    int in_node = 0;
    while ((n = getline(&line, &lcap, stdin)) >= 0) {
        /* Determine first non-space char. */
        size_t p = 0;
        while (p < (size_t)n && (line[p] == ' ' || line[p] == '\t' || line[p] == '\r' || line[p] == '\n')) p++;
        int starts_obj = (p < (size_t)n && line[p] == '{');
        if (!started) {
            /* Root object starts at the first '{'. */
            for (ssize_t i = 0; i < n; i++) {
                char c = line[i];
                if (in_str) {
                    if (esc) esc = 0; else if (c == '\\') esc = 1; else if (c == '"') in_str = 0;
                } else {
                    if (c == '"') in_str = 1;
                    else if (c == '{') { depth++; started = 1; }
                    else if (c == '}') depth--;
                }
            }
            in_str = 0; esc = 0;
            continue;
        }
        if (!in_node) {
            if (depth == 1 && starts_obj) {
                in_node = 1;
                len = 0;
                if (cap < (size_t)n + 1) { cap = (size_t)n + 4096; buf = realloc(buf, cap); }
                memcpy(buf, line, (size_t)n);
                len = (size_t)n;
                for (ssize_t i = 0; i < n; i++) {
                    char c = line[i];
                    if (in_str) {
                        if (esc) esc = 0; else if (c == '\\') esc = 1; else if (c == '"') in_str = 0;
                    } else {
                        if (c == '"') in_str = 1;
                        else if (c == '{') depth++;
                        else if (c == '}') depth--;
                    }
                }
                in_str = 0; esc = 0;
                if (depth == 1) { finish_node(buf, len, target); in_node = 0; }
            } else {
                for (ssize_t i = 0; i < n; i++) {
                    char c = line[i];
                    if (in_str) {
                        if (esc) esc = 0; else if (c == '\\') esc = 1; else if (c == '"') in_str = 0;
                    } else {
                        if (c == '"') in_str = 1;
                        else if (c == '{') depth++;
                        else if (c == '}') depth--;
                    }
                }
                in_str = 0; esc = 0;
            }
        } else {
            if (len + (size_t)n + 1 > cap) { cap = (len + (size_t)n + 1) * 2; buf = realloc(buf, cap); }
            memcpy(buf + len, line, (size_t)n);
            len += (size_t)n;
            for (ssize_t i = 0; i < n; i++) {
                char c = line[i];
                if (in_str) {
                    if (esc) esc = 0; else if (c == '\\') esc = 1; else if (c == '"') in_str = 0;
                } else {
                    if (c == '"') in_str = 1;
                    else if (c == '{') depth++;
                    else if (c == '}') depth--;
                }
            }
            in_str = 0; esc = 0;
            if (depth == 1) { finish_node(buf, len, target); in_node = 0; }
        }
    }
    free(buf); free(line); free(current_file);
    return 0;
}
