#include <windows.h>
#include <stdio.h>

static LONG CALLBACK told( EXCEPTION_POINTERS *e ) {
	CONTEXT *c = e->ContextRecord;
	EXCEPTION_RECORD *r = e->ExceptionRecord;
	char *base = (char*)GetModuleHandleW(NULL);
	if( r->ExceptionCode != EXCEPTION_ACCESS_VIOLATION ) return EXCEPTION_CONTINUE_SEARCH;
	fprintf(stderr, "VIOLATION %s of %p at %p, in the program %llx\n", r->ExceptionInformation[0] ? "write" : "read", (void*)r->ExceptionInformation[1], (void*)c->Rip, (unsigned long long)((char*)c->Rip - base));
	fprintf(stderr, "base %p rax %llx rbx %llx rcx %llx rdx %llx rsi %llx rdi %llx rbp %llx rsp %llx\n", base, c->Rax, c->Rbx, c->Rcx, c->Rdx, c->Rsi, c->Rdi, c->Rbp, c->Rsp);
	fprintf(stderr, "r8 %llx r9 %llx r10 %llx r11 %llx r12 %llx r13 %llx r14 %llx r15 %llx\n", c->R8, c->R9, c->R10, c->R11, c->R12, c->R13, c->R14, c->R15);
	HMODULE m = NULL;
	wchar_t name[600] = {0};
	if( GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCWSTR)c->Rip, &m) ) {
		GetModuleFileNameW(m, name, 599);
		fprintf(stderr, "in %ls + %llx\n", name, (unsigned long long)((char*)c->Rip - (char*)m));
	}
	unsigned long long *s = (unsigned long long*)c->Rsp;
	unsigned long long end = (unsigned long long)base + 0x8000000;
	int n = 0;
	for( int i = 0; i < 4000 && n < 14; i++ ) {
		MEMORY_BASIC_INFORMATION info;
		if( (i & 511) == 0 && (!VirtualQuery(s + i, &info, sizeof(info)) || info.State != MEM_COMMIT) ) break;
		if( s[i] > (unsigned long long)base + 0x1000 && s[i] < end ) { fprintf(stderr, "STACK +%x %llx\n", i * 8, s[i] - (unsigned long long)base); n++; }
	}
	fflush(stderr);
	TerminateProcess(GetCurrentProcess(), 139);
	return EXCEPTION_CONTINUE_SEARCH;
}

__attribute__((constructor)) static void noteViolations( void ) {
	AddVectoredExceptionHandler(1, told);
}
