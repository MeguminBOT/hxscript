#include <windows.h>
#include <stdio.h>

static LONG CALLBACK told( EXCEPTION_POINTERS *e ) {
	CONTEXT *c = e->ContextRecord;
	EXCEPTION_RECORD *r = e->ExceptionRecord;
	char *base = (char*)GetModuleHandleW(NULL);
	fprintf(stderr, "EXCEPTION %lx, %s of %p at %p, in the program %llx\n", (unsigned long)r->ExceptionCode, r->ExceptionInformation[0] ? "write" : "read", (void*)r->ExceptionInformation[1], (void*)c->Rip, (unsigned long long)((char*)c->Rip - base));
	fprintf(stderr, "base %p rax %llx rbx %llx rcx %llx rdx %llx rsi %llx rdi %llx rbp %llx rsp %llx\n", base, c->Rax, c->Rbx, c->Rcx, c->Rdx, c->Rsi, c->Rdi, c->Rbp, c->Rsp);
	fprintf(stderr, "r8 %llx r9 %llx r10 %llx r11 %llx r12 %llx r13 %llx r14 %llx r15 %llx\n", c->R8, c->R9, c->R10, c->R11, c->R12, c->R13, c->R14, c->R15);
	fflush(stderr);
	return EXCEPTION_CONTINUE_SEARCH;
}

__attribute__((constructor)) static void noteViolations( void ) {
	AddVectoredExceptionHandler(1, told);
	fprintf(stderr, "the handler is there\n");
}
