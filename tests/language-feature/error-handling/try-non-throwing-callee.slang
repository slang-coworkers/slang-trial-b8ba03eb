//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// Constructors and `__subscript` accessors cannot be declared `throws`, so a
// `try` clause on a call to them is never valid. It must be rejected with the
// same E30091 diagnostic as a `try` on a non-throwing free function.

enum MyError
{
    Failed
}

struct S
{
    int x;

    __init() { x = 1; }

    __subscript(int i) -> int
    {
        get { return i; }
    }
}

int nonThrowingFunc()
{
    return 1;
}

int testFreeFunc() throws MyError
{
    return try nonThrowingFunc();
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'nonThrowingFunc' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

int testCtor() throws MyError
{
    S s = try S();
//CHECK:  ^^^ callee in 'try' does not throw
//CHECK:  ^^^ 'S.init' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
    return s.x;
}

int testSubscript() throws MyError
{
    S s;
    return try s[0];
//CHECK:   ^^^ callee in 'try' does not throw
//CHECK:   ^^^ 'operator[]' called from a 'try' clause does not throw an error, make sure the callee is marked as 'throws'
}

// A `try` on a throwing callee with a matching `catch` keeps working.

int throwingFunc() throws MyError
{
    throw MyError.Failed;
}

int testCaughtThrow()
{
    do
    {
        return try throwingFunc();
    }
    catch (e : MyError)
    {
        return 0;
    }
}
