// Minimal transcribe.cpp 0.6.0 test double for the Windows x64 --speech worker.
// No model, original transcripts, CUDA runtime or system installation required.
#define API __declspec(dllexport)
typedef unsigned long long U64;
typedef struct { U64 size, begin, end, tokens[2]; const char *text; } Word;
static int count, call, status[8];
static const char *labels[8];

API const char *transcribe_version(void) { return "0.6.0"; }
API U64 transcribe_abi_struct_size(int i) { return i==0 ? 32 : i==2 ? 112 : 48; }
API int transcribe_init_backends(const char *dir) { return 0; }
API void transcribe_model_load_params_init(void *p) {}
API void transcribe_run_params_init(void *p) {}
API int transcribe_open(const char *path, void *p, void *opts, U64 *session) { *session=1; return 0; }
API U64 transcribe_get_model(U64 session) { return 1; }
API const char *transcribe_model_backend(U64 model) { return "CUDA fixture"; }
API void transcribe_session_free(U64 session) {}
API int transcribe_batch_n_results(U64 session) { return count; }
API int transcribe_batch_status(U64 session, int i) { return status[i]; }
API int transcribe_batch_n_words(U64 session, int i) { return status[i] ? -1 : 1; }
API const char *transcribe_batch_full_text(U64 session, int i) { return labels[i]; }
API void transcribe_word_init(Word *w) {}
API int transcribe_batch_get_word(U64 session, int i, int j, Word *w) {
    w->begin=0; w->end=450; w->text=labels[i]; return status[i];
}
API int transcribe_run_batch(U64 session, const float **audio, const int *length, int n, void *opts) {
    count=n;
    ++call;
    for (int i=0; i<n; i++) { status[i]=0; labels[i]="unexpected"; }
    // A restart must submit just the failed clip.
    if (call==1 && n==1 && length[0]==120000) { labels[0]="last"; return 0; }
    if (call==1 && n==4 && length[0]==400800 && length[3]==120000) {
        labels[0]="first"; status[1]=18; labels[2]="third"; status[3]=5;
        return 0;
    }
    if (call==2 && n==2 && length[0]+length[1]==400800 && audio[1]==audio[0]+length[0]) {
        status[0]=19; labels[1]="right"; return 0;
    }
    if (call==3 && n==2 && length[0]+length[1]==200400 && audio[1]==audio[0]+length[0]) {
        labels[0]="left-a"; labels[1]="left-b"; return 0;
    }
    return 99;
}
