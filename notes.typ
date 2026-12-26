#import "@preview/codly:2.0.0" as codly
#show: codly.theme("github-light", accent: rgb("8250df"))
#show raw.where(block: true): codly.new

#set text(font: "Quicksand")

= How C++ Works

```cpp
#include <iostream>

int main()
{
    std::cout << "Hello World!" << std::endl;
    std::cin.get();
}
```

Anything that begins with a `#` is a pre-processor statement. When the compiler receives the source file, it would pre-process all the pre-processor statements.

`#include` will find a file, which in this case is `iostream`, and then take all the contents of that `iostream` file and paste it into the current source file. Files that are included are called header files.

`#include <iostream>` gives the definition of the function `cout`.


The main function is the entry point of the application. The computer will start executing code from this function line by line.

In the above example, it would execute:

+ `std::cout << "Hello World!" << std::endl;`
+ `std::cin.get();`

#import "@preview/calloutly:1.2.1" : calloutly, callout-style, callout, note, tip, important, warning, caution, success, error, code-block-style

#note[
  Notice the `main` function did not return an integrer even though the function signature specifies that the return type is `int`

  This is a special case because we don't have to return any kind of value from the main function. It is assumed to be returning 0.
]

`<<` are actually just an overloaded operator. Think of them as a function.

```cpp
std::cout << "Hello World!" << std::endl;

// is the same as

std::cout.print("Hello World!").print(std::endl);
```

What we are doing here is pushing the `"Hello World"` string into the `cout` and then we push an `endl` endline.


`std:cin.get()` will be waiting for us to press Enter.

== How to get from text in source file to actual executable binary file?

+ Evaluate pre-processor statements before compiling the file
  - In the above example, it includes all the contents of the `iostream` file into the current file.
+ Compiler transforms the C++ code into actual machine code.


Solution Configuration: Debug / Release
  - Set of rules that applies to building of the project
Solution Platform: x64 / x86
  - The platform we are targeting with the current compilation

Header files do not get compiled, only `.cpp` files. Header files are included via the pre-processor statement `#include`.

Every `.cpp` files gets copmiled individually into an `.obj` object file. Once we have all the individual `.obj` files, we need some way to stitch them together into one `.exe` file. The linker takes all the `.obj` files and stitches them together into one `.exe` file.

The compilation error list in Visual Studio is mostly garbage. It might appear to be readable for really small things. Most of the time, it is actually missing information. It works by pausing the output window and look for the word error and then throws it onto the screen. Therefore, we should look at the output window where the compile command is run.

Compiling a single file in the case of `Main.cpp` does not invoke the linker.

Suppose in the `Main.cpp` file, we have:

```cpp
#include <iostream>

void Log(const char* message)
{
    std::cout << message << std::endl;
}

int main()
{
    Log("Hello World!");
    std::cin.get();
}
```

We want to move the `Log` function into a separate file `Log.cpp`.

=== Version 1:

```cpp
// Main.cpp
#include <iostream>

int main()
{
    Log("Hello World!");
    std::cin.get();
}

// Log.cpp
void Log(const char* message)
{
    std::cout << message << std::endl;
}
```

Compiling the code above results in a compilation error because `cout` is not a member of `std`. This is because we have not declared the symbol for `cout`. Every kind of symbol in C++ needs some kind of declaration.

=== Version 2

```cpp
// Main.cpp
#include <iostream>

int main()
{
    Log("Hello World!");
    std::cin.get();
}

// Log.cpp
#include <iostream>

void Log(const char* message)
{
    std::cout << message << std::endl;
}
```

Including the declaration `#include <iostream>` in `Log.cpp` will allow the definition of the `cout` function to be defined.

However, compiling the `Main.cpp` now throws a new error where `Log` is not found. To fix this, we provide a declaration that `Log` exists,i.e. a promise to the compiler that there is a function called `Log`. The compiler will believe us and is not responsible for finding where the `Log` function exists.

- Declaration: A statement that says this symbol / function exists.
- Definition: A statement that defines what the function actually is, i.e the body of the function.

Currently, we can compile both the `Main.cpp` and `Log.cpp` into its object files individually. Once the files have been compiled, the linker will find the definition of the log function and wire it up to the `Main.cpp`. Otherwise, we would get a linker error.

The linker job is to resolve symbols and wire up functions across files. If it cannot find the function definition, it would throw a linker error.

= How the C++ Compiler Works

The compiler transforms the text in the `.cpp` files into an `.obj` files. It needs to pre-process the code and then tokenize the C++ language into a format that the compiler can understand and reason with, i.e. an abstract syntax tree.

Once the AST has been generated, the compiler can start to generate code which is the machine code to be executed.

`.cpp` files are translation units. A file is just another way to feed the compiler the translation unit and it is the programmer's responsibility for telling the compiler what file type and what to do with it.

During the pre-processing stage, the compiler will evaluate every single pre-processing statement.

== Pre-process
=== `#include` pre-processor

`#include` specifies which file to include. The pre-processor will read all of that file and paste it into the current file where the `#include` statement was.

```cpp
// Math.cpp
int multiply(int a, int b)
{
    int result = a * b;
    return result;
#include "EndBrace.h"

// EndBrace.h
}
```

In the above example, the `Math.cpp` file would compile because the `#include "EndBrace.h` would have replaced that line with whatever was in the `EndBrace.h` file, i.e. the `}`.

We can see this using `g++ -E Math.cpp -o Math.i`:

```cpp
# 0 "Math.cpp"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "Math.cpp"
int multiply(int a, int b)
{
    int result = a * b;
    return result;
# 1 "EndBrace.h" 1
}
# 6 "Math.cpp" 2
```

Suppose we do this:

```cpp
#include <iostream>

int multiply(int a, int b)
{
    int result = a * b;
    return result;
}
```

We have about 36k LoC with the `int multiply(int a, int b)` function at the very bottom.

=== `#define` pre-processor

Suppose we have this:

```cpp
// Math.cpp
#define INTEGER int

INTEGER multiply(int a, int b)
{
    INTEGER result = a * b;
    return result;
}
```

The above will get compiled to:
```cpp
# 0 "Math.cpp"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "Math.cpp"


int multiply(int a, int b)
{
    int result = a * b;
    return result;
}
```

If we were to change it to `#define INTEGER cherno` then `INTEGER` would be replaced by `cherno`.

=== `#if` pre-processor

`#if` allows us to include or exclude code based on a given condition

```cpp
// Math.cpp
#if 1
int multiply(int a, int b)
{
    int result = a * b;
    return result;
}
#endif

// Math.i
# 0 "Math.cpp"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "Math.cpp"

int multiply(int a, int b)
{
    int result = a * b;
    return result;
}
```

We notice that the code looks exactly the same as without the pre-processor statement.

```cpp
// Math.cpp
#if 0
int multiply(int a, int b)
{
    int result = a * b;
    return result;
}
#endif

// Math.i
# 0 "Math.cpp"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "Math.cpp"
```

Notice that the code block within the `#if 0` disappears.

== Compiling

The `.obj` file contains the machine code that the CPU will run which is unreadable.

We can use `g++ -S Math.cpp -o Math.s` to get the assembly file which is more readable.

```yasm
	.file	"Math.cpp"
	.text
	.globl	_Z8multiplyii
	.def	_Z8multiplyii;	.scl	2;	.type	32;	.endef
	.seh_proc	_Z8multiplyii
_Z8multiplyii:
.LFB0:
	pushq	%rbp
	.seh_pushreg	%rbp
	movq	%rsp, %rbp
	.seh_setframe	%rbp, 0
	subq	$16, %rsp
	.seh_stackalloc	16
	.seh_endprologue
	movl	%ecx, 16(%rbp)
	movl	%edx, 24(%rbp)
	movl	16(%rbp), %eax
	imull	24(%rbp), %eax
	movl	%eax, -4(%rbp)
	movl	-4(%rbp), %eax
	addq	$16, %rsp
	popq	%rbp
	ret
	.seh_endproc
	.ident	"GCC: (Rev2, Built by MSYS2 project) 14.2.0"
```

The above would be the actual instructions that the CPU would execute.

Using the `-O2` optimisation:

```yasm
	.file	"Math.cpp"
	.text
	.p2align 4
	.globl	_Z8multiplyii
	.def	_Z8multiplyii;	.scl	2;	.type	32;	.endef
	.seh_proc	_Z8multiplyii
_Z8multiplyii:
.LFB0:
	.seh_endprologue
	movl	%ecx, %eax
	imull	%edx, %eax
	ret
	.seh_endproc
	.ident	"GCC: (Rev2, Built by MSYS2 project) 14.2.0"
```

We would get a much shorter assembly file.

=== Constant Folding

Anything that is constant and can be worked out at compile time

```cpp
const char* Log(const char* message)
{
    return message;
}

int multiply(int a, int b)
{
    Log("Multiply");
    return a * b;
}
```

```assembly
	.file	"Math.cpp"
	.text
	.globl	_Z3LogPKc
	.def	_Z3LogPKc;	.scl	2;	.type	32;	.endef
	.seh_proc	_Z3LogPKc
_Z3LogPKc:
.LFB0:
	pushq	%rbp
	.seh_pushreg	%rbp
	movq	%rsp, %rbp
	.seh_setframe	%rbp, 0
	.seh_endprologue
	movq	%rcx, 16(%rbp)
	movq	16(%rbp), %rax
	popq	%rbp
	ret
	.seh_endproc
	.section .rdata,"dr"
.LC0:
	.ascii "Multiply\0"
	.text
	.globl	_Z8multiplyii
	.def	_Z8multiplyii;	.scl	2;	.type	32;	.endef
	.seh_proc	_Z8multiplyii
_Z8multiplyii:
.LFB1:
	pushq	%rbp
	.seh_pushreg	%rbp
	movq	%rsp, %rbp
	.seh_setframe	%rbp, 0
	subq	$32, %rsp
	.seh_stackalloc	32
	.seh_endprologue
	movl	%ecx, 16(%rbp)
	movl	%edx, 24(%rbp)
	leaq	.LC0(%rip), %rax
	movq	%rax, %rcx
	call	_Z3LogPKc
	movl	16(%rbp), %eax
	imull	24(%rbp), %eax
	addq	$32, %rsp
	popq	%rbp
	ret
	.seh_endproc
	.ident	"GCC: (Rev2, Built by MSYS2 project) 14.2.0"
```

We see that `.LFB0` is the `Log` function and called via the `call` instruction.

When we have multiple `.obj` files and the functions are defined in multiple `.obj` files, it is the linker's responsibility to link them all together.

= How the C++ Linker Works

Linking is to find where each symbol and function is and link them together. Even if all the code is written in one file, the application still needs to know the entry point so that the runtime library can jump to there and start executing code.

== Examples

=== Example 1

```cpp
#include <iostream>

void Log(const char* message)
{
    std::cout << message << std::endl;
}

int multiply(int a, int b)
{
    Log("Multiply");
    return a * b;
}
```

Compiling the above would give a linking entry because no entry point has been defined.

- Error codes starting with `C` indicates an error occurred at the compilation step
- Error codes starting wtih `LINK` indicates an error occured at the linking step.

The below code would have compiled okay:

```cpp
#include <iostream>

void Log(const char* message)
{
    std::cout << message << std::endl;
}

int multiply(int a, int b)
{
    Log("Multiply");
    return a * b;
}

int main() {
    
}
```

=== Example 2

```cpp
// Math.cpp
#include <iostream>

int Multiply(int a, int b)
{
    Log("Multiply");
    return a * b;
}

int main() {
    std::cout << Multiply(5, 8) << std::endl;
    std::cin.get();
}

// Log.cpp
#include <iostream>

void Log(const char *message)
{
    std::cout << message << std::endl;
}
```

We now move the `Log` function into a separate file `Log.cpp`. The compilation of `Math.cpp` into the executable file will fail because the file has no knowledged that a function called `Log` exists.

Therefore, we add declaration in the `Math.cpp` file with the function signature of the actual `Log` function.

```cpp
#include <iostream>

void Log(const char *message);

int Multiply(int a, int b)
{
    Log("Multiply");
    return a * b;
}

int main() {
    std::cout << Multiply(5, 8) << std::endl;
    std::cin.get();
}
```

==== Unresolved External Symbol

Linker cannot find something that it needs.

For example, if we refactor `Log` to `Logr`. The compilation would fail again. However,if we comment out the `Log(message)` line, the compilation would pass because we never called that function.

If we comment out the `Multiply` function instead and not the `Log("Multiply")` line, we would still get the linking error even though we never call the `Log` function. This is because we could technically be using it in another file and the linker would need to use that.

If we were to declare that the function is only used for that translation unit:
```cpp
static int Multiply(int a, int b) {
  Log("Multiply");
  return a * b;
}
```

==== Duplicate symbols

Functions or variables that have the same name parameters. The linker will deem it as ambiguous and not know which function to use.

- `inline`: override the called function
- Move the definition to one translation unit and leave the declaration only in `Log.h`

= Variables in C++

Variable allow us to name a piece of data stored in memory so that we can refer to it. It will be stored in the stack or the heap.

Primitive Data Types:
- Only distinction is the size of the variable type.

```
type name = value

// value is optional
```

`int` has a size of 4 bytes but the actual size depends on the compiler.
- Because it is 4 bytes large, we are limited to the range of numbers we can store in an `int` type.

Signed integers `int` store from around -2 billion to +2 billion. Anything larger will need a larger data type; otherwise will run into integer overflow error.

With 4 bytes of data, we can store $4 times 8 = 32$bits. Therefore, since it is signed variable, one of the 32 bits must be for the sign to indicate if positive or negative. Minimum value of $- 2^31$ and a maximum value of $2^31$.

Unsigned integrs do not have a sign and is declared as:

```cpp
unsigned int variable = 8;
```
This gives us 32 bits to play with and hence the range is from 0 to $2^32$ instead, which is double of the maximum of the signed integer.

#pagebreak()

== Data Types

- `char`: 1 byte
- `short`: 2 byte
- `int`: 4 bytes
- `long`: usually 4 bytes depending on compiler
- `long long`: 8 bytes

`char` is also traditionally used to store characters. The character will be converted to its equivalent numerical ASCII value.

```cpp
char character = 'A';   // Prints 'A'
char character = 65;    // Still prints 'A'
```

This is because `cout` treats the `char` as a character but it is changed to a `short`, it would be treated as a number.

== Decimal Values

- `float`: decimal value that occupies 4 bytes of data
    - Need to append a `f` to mark it as a float `float variable = 5.5f`
- `double`: decimal value that occupies 8 bytes of data

== Boolean

- `bool`: either true (1) or false (0)
    - occupies one byte of memory

Representing a `bool` technically only requires 1 bit to represent. However, when addressing memory, there is no way to address individual bits and hence we can only use the lowest denominator, i.e. one byte. We can also be really smart about it and store 8 `bool` variables as one byte.

== `sizeof` operator

Using `sizeof` gives the amount of space that variable takes up.

```cpp
// parentheses are optional
sizeof bool
sizeof(bool)        // 1
sizeof(int)         // 4
sizeof(double)      // 8
```

== Pointers and References

- `bool*` is a pointer
- `bool&` is a reference

Pointers and references will be covered in a later section.

= Functions in C++

Functions are blocks of code written to perform a specific task. They do not belong to a class; functions that belong to a class are called methods.

Format is `returnType functionName(parameters: optional)`.
- `void` means the function returns nothing

```cpp
int Multiply(int a, int b)
{
    return a * b;
}
int result = Multiply(3, 2);
```

== Case 1: Repeated Work

```cpp
int result = Multiply(3, 2);
std::cout << result << std::endl;
int result2 = Multiply(8, 5);
std::cout << result2 << std::endl;
int result3 = Multiply(90, 45);
std::cout << result3 << std::endl;
```

We can instead create function `MultiplyAndLog` to do the multiplication and the logging:
```cpp
void MultiplyAndLog(int a, int b)
{
    int result = Multiply(a, b);
    std::cout << result << std::endl;
}
```

Every time we call a function, the compiler generates a call instruction. In a running program that would need to create the entire stack frame and push it onto the stack the parameters, the return address and we jump to a different part of the directory for the instructions. This takes time and hence slows down the program.

== Case 2: Main function returns nothing

A function with the return type needs to return a value. Only the main function is exempt from returning value.

= C++ Header Files

A place store declarations for functions.

```cpp
// Log.cpp
void InitLog()
{
    Log("Initializing Log");
}
```

The file `Log.cpp` does not know about the `Log` which exists in a different file. Therefore, we need to tell it that the `Log` function exists but it exists in a different file.

```cpp
void Log(const char* message);

void InitLog()
{
    Log("Initializing Log");
}
```

Instead of copying and pasting the function declaration each time we want to use the `Log` function, we can instead use a header file.

A header file gets included into `.cpp` files via `#include` pre-processor statement.

```cpp
// Log.h
void Log(const char* message);

// Log.cpp
#include "Log.h"

void InitLog()
{
    Log("Initializing Log");
}

// Main.cpp
#include <iostream>
#include "Log.h"

int main()
{
    InitLog();
    Log("Hello World")  ;
    std::cin.get();
}
```

Sometimes there would be a `#pragma once` statement at the top of the header file. `#pragma once` means that include the header file only once, i.e. a header guard. In a single translation unit, there would only be one copy of that header file. This is to prevent duplicate errors from copying and pasting that file multiple times.

```cpp
#pragma once

struct Player {};
```

In the above example, if we reference the header file twice, there would be two structures with the same name, i.e. re-definition of struct error.

== Alternative Way of Defining Header Guards

```cpp
#ifndef _LOG_H
#define _LOG_H

void InitLog();
void Log(const char* message);

struct Player {};

#endif
```

- `#ifndef` checks if `_LOG_H` is defined.
- If not defined, `#define` would define `_LOG_H`.
- If it has been defined, then we would not include the next three lines of code.

== Discrepancy between `#include` statements

Some uses the quotes; others use the angular brackets. When compiling a program, we can tell the compiler certain include PATH to folders in the computer, i.e. compiler searches the include PATH for the files needed.

Quotes are used to include files that are relative to the current file.

```cpp
#include "../Log.h"     // Goes up to parent directory
#include <iostream>     // Search inside the include directory
```

Header files that are in the C standard library would have a `.h` extension. However, C++ standard library files do not have, i.e. `iostream`.

= Debugging in C++

- Breakpoints on any line of code where execution will pause on that line
    - Take a look at the memory of the state at that point

```cpp
#include <iostream>
#include "Log.h"

int main()
{
    int a = 8;
    a++;
    const char* string = "Hello";

    for (int i = 0; i < 5; i++)
    {
        const char c = string[i];
        std::cout << c << std::endl;
    }
    Log("Hello World");
    std::cin.get();
}
```

- On line 6, before `int a = 8;` is executed, the value of `a` is the memory address of the variable `a`.
- `watch` allows us to monitor the variable

#pagebreak()

= Conditions and Branches in C++

Evaluation of actual condition and jump to branch depending on that evaluation.

The entire application and the branches are loaded into memory. After evaluating the condition, the CPU will then jump to the part of the memory for that specific branch and start executing the instructions in that branch. Therefore, branches will incur a little overhead.

```cpp
int x = 5;

if (x == 5) 
{
    Log("Hello World");
}
```

== Practical Condition Examples

```cpp
// This is harder to debug
if (x == 5) Log("Hello World");

// Setting a breakpoint can separate the two statements
if (x == 5) 
    Log("Hello World");

// Else if and else statement
const char* ptr = nullptr;
if (ptr)
    Log(ptr);
else if (ptr == "Hello")
    Log("Ptr is Hello.")
else
    Log("Ptr is null");
```

`else if` branch only runs if the previous branch fails the condition check. The `if(ptr == "Hello")` branch would run below:

```cpp
const char* ptr = "Hello";
if (ptr)
    Log(ptr);
if (ptr == "Hello")
    Log("Ptr is Hello.")
else
    Log("Ptr is null");
```

= Loops in C++

== `for` Loops
```cpp
for (variable instantiation; condition; code called before next iteration)
{
    // Code Block
}
```

The below examples are also valid code:

```cpp
// Iterator initialized outside for loop
int i = 0;
for ( ; i < 5; i++)
{
    Log("Hello World!");
}

// Increment step implemented within for loop
int i = 0;
for ( ; i < 5; )
{
    Log("Hello World!");
    i++;
}
```

== `while` Loops

```cpp
while (condition)
{
    // Code Block
}

do
{
    // body executed at least once no matter what
} while (condition);
```

= Control Flow in C++

== `continue`

Can only be used inside a loop; Goes to the next iteration of the loop

== `break`

Gets out of the loop; Sometimes used in switch statements

== `return`

Exits a function but needs to return a value based on the function declaration.

#pagebreak()

= Pointers in C++

A pointer is a number which stores a memory address. A memory is like a single street with rows of houses where every house would have an address. Each house is one byte of memory.

== Simplest Pointer: Typeless Pointer
```cpp
// Void pointer, i.e. the typeless pointer
void* ptr = 0;
```

If a pointer is assigned a type, the data at that address can be presumed to be of that type assigned.

`void* ptr = 0` is an invalid pointer because we are trying to give `ptr` the invalid memory address of 0. However, it is okay for a pointer to be in an invalid state. By doing `void* ptr = 0`, we assign `NULL` to the pointer.

```cpp
void* ptr = 0;
void* ptr = NULL;
void* ptr = nullptr;
```

== Typed Pointers

Every variable created has an associated memory address where the value of that variable is stored.

`&var` gives the memory address of `var`.

```cpp
int var = 8;
void* ptr = &var;
```

If we were to check the memory address given by `ptr`, we would see `08 00 00 00` where we have 4 bytes of data.

If we do this instead:
```cpp
int* ptr = &var;
```

The type of the pointer does not matter because the pointer will still be an integer that corresponds to the memory address. Types are useful for manipulation of the memory.

== Reading and Writing a Pointer

=== De-Referencing

`&` retrieves the memory address of that variable.
`*` retrives the value at that memory address.

```cpp
int var = 8;
int* ptr = &var;
// De-reference pointer to access value of 8
*ptr;
// De-reference and write new value to address
*ptr = 10;
LOG(var);       // Prints value of 10 instead of 8
```

Note: we cannot assign a value to a `void` pointer. Hence if `void* ptr = &var` and then we try to do `*ptr = 10`, that is not allowed.

Types help to tell the compiler how many bytes the variable requires. However, we can still make mistakes.

== Heap Allocation Example

```cpp
char* buffer = new char[8];
memset(buffer, 0, 8);

delete[] buffer;
```

In the above code, we allocated 8 bytes of memory and it returns a pointer to the beginning of the block of memory.

`memset` takes in a pointer to the beginning of the block of memory and sets it all 8 bytes to 0.

Once we are done with the buffer, we need to delete the allocated memory using `delete[] buffer`.

== Pointers to Pointers

Pointers themselves are just variables and are also stored in memory. Therefore, we can have double pointers, a pointer that points to another pointer.

```cpp
char** ptr = &buffer;
```

The above stores a pointer to the pointer that points to the memory address at the beginning of `buffer`.

= References in C++

Pointers and references are roughly the same thing in terms of what the computer can do.

A reference is a way to reference an existing variable. Unlike pointers where we can create a new pointer variable, we cannot do that with references. References must reference an already existing variable; they are not new variables. They do not occupy memory or storage.

== Syntax and Usage

```cpp
int a = 5;
int* b = &a;
int& ref = a;
```

`int&` is part of the type. We have created an alias referencing `a` and use `ref` as if it was `a`.

== Passing by Reference

```cpp
void Increment(int value)
{
    value++;
}

int a = 5;
Increment(a);
LOG(a);
```

The above code would copy the value of a, i.e. 5 into the function `Increment` and create a new variable called `value`. When we run the above code, we would end up with `5` still printed in the console instead of `6`.

To increment the value of `a`, we need to pass it in by reference. We do that by passing the memory address of the variable so that we can look up that memory address and update that value.

```cpp
void Increment(int* value)
{
    (*value)++;
}

int a = 5;
Increment(&a);
```

Without the de-referencing operator `value++` would increment the memory address instead. `*value++` increments first then de-references. `(*value)++` de-references first then increments.


=== Using references

```cpp
void Increment(int& value)
{
    value++;
}

int a = 5;
Increment(a);
```

We pass in `a` by reference and do the same thing as in the previous code block.

== Constraints of References

Once a reference is declared, we cannot change that reference. A reference needs to be assigned to something during Initialization.

```cpp
int a = 5;
int b = 8;
int& ref = a;
ref = b;
```

The line `ref = b` would set the value of `a` to be equal to `b`.

To change a reference, we need to:

```cpp
int a = 5;
int* ref = &a;
*ref = 2;           // De-reference first then set new value
ref = &b
```

= Classes in C++

C++ supports Object-Oriented Programming (OOP) but does not enforce it.

The names of classes need to be unique because the class name would serve as a type.

```cpp
class Player
{
    // Definition
    int x, y;
    int speed;
};

Player player;      // Instance of Player object
```

By default, the visibility of the variables are private. Therefore, we need to do:

```cpp
class Player
{
public:
    int x, y;
    int speed;
}
```

== Writing Functions for Classes

We can create a function and then pass in the reference to that object.

```cpp
void Move(Player& player, int xa, int ya)
{
    player.x += xa * player.speed;
    player.y += ya * player.speed;
}

Player player;
Move(player, 1, -1);
```

Classes can contain functionality so the `Move` function can be moved into the `Player` class.

```cpp
class Player
{
public:
    int x, y;
    int speed;

    void Move(int xa, int ya)
    {
        x += xa * speed;
        y += ya * speed;
    }
};

Player player;
player.Move(0,5);
```

= Classes vs Structs in C++

The difference is due to visibility where classes have its variables and functions private by default but structs have its variables and functions public by default.

```cpp
struct Player
{
    int x, y;
    int speed;

    void Move(int xa, int ya)
    {
        x += xa * speed;
        y += ya * speed;
    }
};
```

To indicate something is private within a struct, we need to explicitly specify it to be private.

== Usage in Code Differences

The reason for the existence of structs is to maintain backward compatiability with C which does not have classes but have structures.

Cherno uses structs whenever possible when dealing with plain old data (POD), i.e. some structure that represents a variable.

```cpp
struct Vec2
{
    float x, y

    void Add(const Vec2& other)
    {
        x += other.x;
        y += other.y;
    }
}
```

The above is just a representation of two floats and does not contain massive amount of functionality unlike a `Player` class.

Inheritance is not to be used with structs; use a class instead.

= How to Write a C++ Class

We will be designing a `Log` class which prints warnings, errors and trace messages.

== Basic Log Class

```cpp
#include <iostream>

class Log
{
public:
    const int LogLevelError = 0;
    const int LogLevelWarning = 1;
    const int LogLevelInfo = 2;
private:
    int m_LogLevel = LogLevelInfo;         // _ indicates private class member variable
public:
    void SetLevel(int level)
    {
        m_LogLevel = level;
    }

    void Error(const char* message)
    {   
        if (m_LogLevel >= LogLevelError)
            std:: cout << "[ERROR]: " << message << std::endl;
    }

    void Warn(const char* message)
    {
        if (m_LogLevel >= LogLevelWarning)
            std:: cout << "[WARNING]: " << message << std::endl;
    }

    void Info(const char* message)
    {
        if (m_LogLevel >= LogLevelInfo)
            std:: cout << "[INFO]: " << message << std::endl;
    }
};

int main()
{
    Log log;
    log.SetLevel(log.LogLevelWarning);
    log.Warn("Hello!");
    log.Error("Hello!");
    log.Info("Hello!");
    std::cin.get();
}
```

= Static in C++

Static outside of a class or struct means the linkage of that symbol is only going to be internal. Whereas a static variable inside a class or struct means that variable is going to share memory with all instances of the class, i.e. across all instances, there is only going to be one instance of that variable/method.

== Outside of a Class/Struct

```cpp
static int s_Variable = 5;
```

The above line of code means that this variable is only going to be linked internally within the translation unit. A static variable or function means that when it comes time to link those actual functions or variables to actually defined symbols, the linker will not look outside of the scope of the current translation unit for that symbol definition.

```cpp
// Main.cpp
#include <iostream>

int s_Variable = 10;

int main()
{
    std::cout << s_Variable << std::endl;
    std::cin.get();
}

// Static.cpp
int s_Variable = 5;
```

By itself, we can compile `Main.cpp`. However, if we include `Static.cpp`, during the linking stage, the linker will throw an error because the global `s_Variable` has already been defined.

```cpp
// Main.cpp
#include <iostream>

extern int s_Variable;

int main()
{
    std::cout << s_Variable << std::endl;
    std::cin.get();
}

// Static.cpp
int s_Variable = 5;
```

The `extern` keyword means that the linker will look for the variable `s_Variable` in an external translation unit, i.e. external linking.

However, if we mark `s_Variable` as static, the linker will not see it in a global scope and it is similar to marking the `s_Variable` as private.

The same applies for functions:
```cpp
// Main.cpp
#include <iostream>

extern int s_Variable;

void Function()
{

}

int main()
{
    std::cout << s_Variable << std::endl;
    std::cin.get();
}

// Static.cpp
static int s_Variable = 5;

static void Function()
{
    
}
```

When we declare that static variable, it is only going to be visible to that C++ file that it was declared in.

We can also declare the static variable in the header file and then include that header file in different translation units. 

You should use static when you do not want the variable to be global.

= Static for Classes and Structs in C++

`static` within a class means that there is only going to be one instance of that variable across all instances. A change in one class instance would propagate that change.

In a static method, we cannot write code that refers to a class instance because the static method is not link to any class instance.

```cpp
#include <iostream>

struct Entity
{
    static int x, y;

    static void Print()
    {
        std::cout << x << " , " << y << std::endl;
    }
};

// Define the static variables
int Entity::x;
int Entity::y;

int main()
{
    Entity e;
    e.x =2;
    e.y = 3;

    Entity e1;
    // Can refer to them like this instead, i.e. two variables in the Entity namespace
    Entity::x = 5;
    Entity::y = 8;

    e.Print();
    Entity::Print();
    std::cin.get();
}
```

However, we cannot keep the variables non-static but the method static. This is because static methods cannot access non-static variables.
