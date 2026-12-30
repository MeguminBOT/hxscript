#!/usr/bin/env python
"""Applies this repository's hxcpp fixes to whichever hxcpp a build actually links.

    python patches/apply-hxcpp.py            apply, and say what was already there
    python patches/apply-hxcpp.py --check    report only, change nothing
    python patches/apply-hxcpp.py --revert   put the originals back
    python patches/apply-hxcpp.py --path X   use the hxcpp at X rather than asking haxelib
    python patches/apply-hxcpp.py --help     this text

`--check` exits 1 when there is work to do and 0 when there is not, so it can gate a build. Any
argument this list does not name is refused rather than ignored, since a mistyped `--revert` would
apply and a mistyped `--check` would write.

There are easier routes than this script. libhxcpp, the C++ runtime hxScript asks for, carries
every fix here already, and this script says so and changes nothing when pointed at it:

    haxelib install libhxcpp
    haxelib run libhxcpp setup

On hxcpp, they are already applied on MeguminBOT/hxcpp, branch patched-hxscript, and nothing
else about that branch diverges from upstream:

    haxelib git hxcpp https://github.com/MeguminBOT/hxcpp patched-hxscript

This script is for a project that would rather patch the hxcpp it already has, or that tracks
upstream and wants the fixes reapplied after each pull.

Each fix is written out as literal before and after text rather than as a diff, because a diff needs
matching line endings and an hxcpp checkout on Windows may have either. Applying is idempotent: a
fix already present is reported and skipped, so this can be run after every `haxelib upgrade`.

Every fix is described in HXCPP-ISSUES.md, which is where the reasoning lives. The numbers here are
that file's numbers, and the issues covered are the ones `COVERS` names below.

Nothing is written unless every fix that is not already applied matched exactly. A partial apply
would leave hxcpp in a state nobody has tested.
"""

import os
import subprocess
import sys

# The prepatched branch, which is the other way to get the fixes.
FORK = 'https://github.com/MeguminBOT/hxcpp'
FORK_BRANCH = 'patched-hxscript'
FORK_HINT = ('           or take an hxcpp with them put in:\n'
             '             haxelib git hxcpp %s %s' % (FORK, FORK_BRANCH))

# One entry per fix: the issue it closes, the file, and the text before and after. `others` holds the
# same pair as other versions of hxcpp write it, and `own` the texts of versions that have a fix of their own.
# `count` is how many places a fix changes, where that is not one: a number for each way the versions have it.
FIXES = [
    {
        'issue': 1,
        'name': 'a member declared Bool gets fsBool storage',
        'file': 'src/hx/cppia/CppiaVars.cpp',
        'before': """      switch(exprType)
      {
         case etInt: ioOffset += sizeof(int); storeType=fsInt; break;
         case etFloat: ioOffset += sizeof(Float);storeType=fsFloat;  break;
         case etString: ioOffset += sizeof(String);storeType=fsString;  break;
         case etObject: ioOffset += sizeof(hx::Object *);storeType=fsObject;  break;
         case etVoid:
         case etNull:
            break;
      }""",
        'after': """      storeType = typeId==0 ? fsObject : fieldStorageFromType(type);

      switch(storeType)
      {
         case fsBool: ioOffset += sizeof(int); break;
         case fsByte: ioOffset += sizeof(int); break;
         case fsInt: ioOffset += sizeof(int); break;
         case fsFloat: ioOffset += sizeof(Float); break;
         case fsString: ioOffset += sizeof(String); break;
         case fsObject: ioOffset += sizeof(hx::Object *); break;
         case fsUnknown:
            break;
      }""",
        'own': ["""      storeType = typeId==0 ? fsObject : fieldStorageFromType(type);
      ioOffset += sTypeSize[exprType];"""],
    },
    {
        'issue': 2,
        'name': 'DataVal reports itself as a boolean to the JIT',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   const char *getName() HXCPP_OVERRIDE { return "DataVal"; }

   ExprType getType() HXCPP_OVERRIDE { return (ExprType)ExprTypeOf<T>::value; }""",
        'after': """   const char *getName() HXCPP_OVERRIDE { return "DataVal"; }

   bool isBoolInt() HXCPP_OVERRIDE { return ExprTypeIsBool<T>::value; }

   ExprType getType() HXCPP_OVERRIDE { return (ExprType)ExprTypeOf<T>::value; }""",
        'others': [("""   const char *getName() { return "DataVal"; }

   ExprType getType() { return (ExprType)ExprTypeOf<T>::value; }""",
                    """   const char *getName() { return "DataVal"; }

   bool isBoolInt() { return ExprTypeIsBool<T>::value; }

   ExprType getType() { return (ExprType)ExprTypeOf<T>::value; }""")],
    },
    {
        'issue': 3,
        'name': 'convert moves registers with a width, so the JIT accepts them',
        'file': 'src/hx/cppia/CppiaCompiler.cpp',
        'before': """                     move(sJitArg0, inSrc);
                     add( sJitTemp1, inTarget.getReg(), inTarget.offset );
                     callNative( (void *)intToStr, sJitArg0.as(jtInt), sJitTemp1.as(jtPointer));""",
        'after': """                     move(sJitArg0.as(jtInt), inSrc.as(jtInt));
                     add( sJitTemp1, inTarget.getReg(), inTarget.offset );
                     callNative( (void *)intToStr, sJitArg0.as(jtInt), sJitTemp1.as(jtPointer));""",
    },
    {
        'issue': 3,
        'name': 'convert moves an object with a width, for objToStr',
        'file': 'src/hx/cppia/CppiaCompiler.cpp',
        'before': """                  move(sJitArg0, inSrc);
                  add( sJitTemp1, inTarget.getReg(), inTarget.offset );
                  callNative( (void *)objToStr, sJitArg0.as(jtPointer), sJitTemp1.as(jtPointer) );""",
        'after': """                  move(sJitArg0.as(jtPointer), inSrc.as(jtPointer));
                  add( sJitTemp1, inTarget.getReg(), inTarget.offset );
                  callNative( (void *)objToStr, sJitArg0.as(jtPointer), sJitTemp1.as(jtPointer) );""",
    },
    {
        'issue': 3,
        'name': 'convert moves an object with a width, for objToFloat',
        'file': 'src/hx/cppia/CppiaCompiler.cpp',
        'before': """                  move(sJitArg0, inSrc);
                  makeAddress(sJitTemp1,inTarget);
                  callNative( (void *)objToFloat, sJitArg0.as(jtPointer), sJitTemp1.as(jtPointer));""",
        'after': """                  move(sJitArg0.as(jtPointer), inSrc.as(jtPointer));
                  makeAddress(sJitTemp1,inTarget);
                  callNative( (void *)objToFloat, sJitArg0.as(jtPointer), sJitTemp1.as(jtPointer));""",
        'own': ["""                     move(sJitArg0.as(jtPointer), src);
                     src = sJitArg0.as(jtPointer);"""],
    },
    {
        'issue': 7,
        'name': 'a jitted throw is raised at the boundary instead of left on the context',
        'file': 'src/hx/cppia/CppiaFunction.cpp',
        'count': (2,),
        'before': """   if (compiled)
   {
      AutoFrame frame(ctx);
      //printf("Running compiled code...\\n");
      compiled(ctx);
      //printf("Done.\\n");
   }
   else""",
        'after': """   if (compiled)
   {
      {
      AutoFrame frame(ctx);
      //printf("Running compiled code...\\n");
      compiled(ctx);
      //printf("Done.\\n");
      }
      if (ctx->exception)
      {
         Dynamic caught = ctx->exception;
         ctx->exception = nullptr;
         HX_STACK_DO_THROW(caught);
      }
   }
   else""",
        'own': ["""      if (ctx->exception)
         raiseScriptException(ctx);"""],
    },
    {
        'issue': 7,
        'name': 'a jitted closure raises its exception rather than answering null',
        'file': 'src/hx/cppia/CppiaFunction.cpp',
        'before': """         if (!ctx->exception)
         {
            switch(function->returnType)""",
        'after': """         if (ctx->exception)
         {
            Dynamic caught = ctx->exception;
            ctx->exception = nullptr;
            HX_STACK_DO_THROW(caught);
         }

         {
            switch(function->returnType)""",
        'own': ["""         else
            raiseScriptException(ctx);"""],
    },
    {
        'issue': 9,
        'name': 'a cast asks an enum for its own values',
        'file': 'include/hx/Object.h',
        'before': """   static hx::Class &__SGetClass();
   static void __boot();
};

// --- hx::ObjectPtr ---""",
        'after': """   static hx::Class &__SGetClass();
   static void __boot();
};

template <typename T>
inline auto IsInstanceOfType(hx::Object *inPtr, int) -> decltype(T::_hx_isEnumValueOf(inPtr))
{
   return T::_hx_isEnumValueOf(inPtr);
}

template <typename T>
inline bool IsInstanceOfType(hx::Object *inPtr, long)
{
   return inPtr->_hx_isInstanceOf(T::_hx_ClassId);
}

// --- hx::ObjectPtr ---""",
    },
    {
        'issue': 9,
        'name': 'a pointer to an enum takes only its values',
        'file': 'include/hx/Object.h',
        'before': 'mPtr = inPtr->_hx_isInstanceOf(OBJ_::_hx_ClassId) ? reinterpret_cast<OBJ_*>(inPtr) : 0;',
        'after': 'mPtr = ::hx::IsInstanceOfType<OBJ_>(inPtr, 0) ? reinterpret_cast<OBJ_*>(inPtr) : 0;',
        'others': [('mPtr = inPtr->_hx_isInstanceOf(OBJ_::_hx_ClassId) ? reinterpret_cast<OBJ_ *>(inPtr) : 0;',
                    'mPtr = ::hx::IsInstanceOfType<OBJ_>(inPtr, 0) ? reinterpret_cast<OBJ_ *>(inPtr) : 0;')],
    },
    {
        'issue': 9,
        'name': 'is asks an enum for its own values',
        'file': 'include/hx/Class.h',
        'before': '	return inPtr && inPtr->_hx_isInstanceOf(T::_hx_ClassId);',
        'after': '	return inPtr && ::hx::IsInstanceOfType<T>(inPtr, 0);',
        'others': [("""                     inPtr->_hx_isInstanceOf(T::_hx_ClassId)
""", """                     ::hx::IsInstanceOfType<T>(inPtr, 0)
""")],
    },
    {
        'issue': 9,
        'name': 'an enum knows its own values',
        'file': 'include/hx/Macros.h',
        'before': """   static ::hx::ObjectPtr< ::hx::Class_obj> &__SGetClass() { return __mClass; }


#define HX_DECLARE_IMPLEMENT_DYNAMIC""",
        'after': """   static ::hx::ObjectPtr< ::hx::Class_obj> &__SGetClass() { return __mClass; } \\
   static inline bool _hx_isEnumValueOf(::hx::Object *inPtr) { return __mClass.mPtr ? inPtr->__GetClass().mPtr == __mClass.mPtr : inPtr->_hx_isInstanceOf(::hx::clsIdEnum); }


#define HX_DECLARE_IMPLEMENT_DYNAMIC""",
    },
    {
        'issue': 9,
        'name': 'an enum knows its own values, with a fixed number of arguments',
        'file': 'include/hx/MacrosFixed.h',
        'before': """   static ::hx::ObjectPtr< ::hx::Class_obj> &__SGetClass() { return __mClass; }


#define HX_DECLARE_IMPLEMENT_DYNAMIC""",
        'after': """   static ::hx::ObjectPtr< ::hx::Class_obj> &__SGetClass() { return __mClass; } \\
   static inline bool _hx_isEnumValueOf(::hx::Object *inPtr) { return __mClass.mPtr ? inPtr->__GetClass().mPtr == __mClass.mPtr : inPtr->_hx_isInstanceOf(::hx::clsIdEnum); }


#define HX_DECLARE_IMPLEMENT_DYNAMIC""",
    },
    {
        'issue': 10,
        'name': 'Enum is a type of its own',
        'file': 'include/Enum.h',
        'before': """// Enum (ie enum object class def)  is the same as Class.
typedef hx::Class Enum;
""",
        'after': """// Enum (ie enum object class def) holds a Class, and is a type of its own so that
// classes and enums can be told apart.
struct Enum : public hx::Class
{
   Enum() { }
   template<typename T>
   Enum(const T &inValue) : hx::Class(inValue) { }
};

namespace hx
{
   HXCPP_EXTERN_CLASS_ATTRIBUTES hx::Class &GetEnumClass();

   template<>
   inline hx::Class &ClassOf< ::Enum >() { return GetEnumClass(); }
}
""",
    },
    {
        'issue': 10,
        'name': 'Enum has a class object of its own',
        'file': 'src/hx/Class.cpp',
        'before': """Class Class_obj__mClass;

Class  Class_obj::__GetClass() const { return Class_obj__mClass; }
Class &Class_obj::__SGetClass() { return Class_obj__mClass; }
""",
        'after': """Class Class_obj__mClass;
Class Enum_obj__mClass;

Class  Class_obj::__GetClass() const { return Class_obj__mClass; }
Class &Class_obj::__SGetClass() { return Class_obj__mClass; }
Class &GetEnumClass() { return Enum_obj__mClass; }
""",
    },
    {
        'issue': 10,
        'name': 'the class object of Enum is made',
        'file': 'src/hx/Class.cpp',
        'before': """HX_CSTRING("Class"),TCanCast<Class_obj>,sNone,sNone, 0,0 , 0, 0 );
}""",
        'after': """HX_CSTRING("Class"),TCanCast<Class_obj>,sNone,sNone, 0,0 , 0, 0 );
Static(Enum_obj__mClass) = hx::_hx_RegisterClass(HX_CSTRING("Enum"),TCanCast<Class_obj>,sNone,sNone, 0,0 , 0, 0 );
}""",
    },
    {
        'issue': 10,
        'name': 'is Class and is Enum tell the two apart',
        'file': 'src/hx/StdLibs.cpp',
        'before': """   if (c==null())
      return false;
   return c->CanCast(inValue.GetPtr());
}""",
        'after': """   if (c==null())
      return false;
   if (c.mPtr==hx::Class_obj::__SGetClass().mPtr || c.mPtr==hx::GetEnumClass().mPtr)
   {
      hx::Class_obj *value = dynamic_cast<hx::Class_obj *>(inValue.GetPtr());
      return value && value->__IsEnum()==(c.mPtr==hx::GetEnumClass().mPtr);
   }
   return c->CanCast(inValue.GetPtr());
}""",
    },
    {
        'issue': 11,
        'name': 'a member that holds an object is reached at its place, not by its name',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """            case fsObject:
            case fsByte:
            case fsUnknown:
                forceNamedAccess = true;
                break;""",
        'after': """            case fsObject:
#if (HXCPP_API_LEVEL < 500)
               replace = object ?
                     (CppiaExpr*)new MemReference<hx::Object *,locObj>(this,offset,object):
                     (CppiaExpr*)new MemReference<hx::Object *,locThis>(this,offset);
                  break;
#endif
            case fsByte:
            case fsUnknown:
                forceNamedAccess = true;
                break;""",
        'own': ["""            case fsObject:
#if (HXCPP_API_LEVEL<500)
               replace = object ?
                     (CppiaExpr*)new MemReference<hx::Object *,locObj>(this,offset,object):""",
                """            case fsObject:
               replace = object ?
                     (CppiaExpr*)new MemReference<hx::Object *,locObj>(this,offset,object):"""],
    },
    {
        'issue': 12,
        'name': "HXCPP_CPPIA_CHECK_POINTER reaches the C++ compiler",
        'file': 'toolchain/common-defines.xml',
        'before': """ <flag value="-DHXCPP_CHECK_POINTER" if="HXCPP_CHECK_POINTER" tag="haxe" />
 <flag value="-DHXCPP_STACK_TRACE\"""",
        'after': """ <flag value="-DHXCPP_CHECK_POINTER" if="HXCPP_CHECK_POINTER" tag="haxe" />
 <flag value="-DHXCPP_CPPIA_CHECK_POINTER" if="HXCPP_CPPIA_CHECK_POINTER" tag="haxe" />
 <flag value="-DHXCPP_STACK_TRACE\"""",
    },
    {
        'issue': 12,
        'name': 'a script that uses null raises an error',
        'file': 'src/hx/cppia/Cppia.h',
        'before': """#ifdef HXCPP_CHECK_POINTER
   #ifdef HXCPP_GC_CHECK_POINTER
      #define CPPIA_CHECK(obj) if (!obj) NullReference("Object", false);  GCCheckPointer(obj);
   #else
      #define CPPIA_CHECK(obj) if (!obj) NullReference("Object", false);
   #endif
#else
   #define CPPIA_CHECK(obj) { }
#endif
""",
        'after': """#if defined(HXCPP_CHECK_POINTER) || defined(HXCPP_CPPIA_CHECK_POINTER)
   #define CPPIA_CHECKS_NULL
   #ifdef HXCPP_GC_CHECK_POINTER
      #define CPPIA_CHECK(obj) if (!obj) NullReference("Object", false);  GCCheckPointer(obj);
   #else
      #define CPPIA_CHECK(obj) if (!obj) NullReference("Object", false);
   #endif
#else
   #define CPPIA_CHECK(obj) { }
#endif

// The list a script reads from, writes to or calls, which has to be there
static inline hx::Object *runNotNull(CppiaExpr *inExpr, CppiaCtx *ctx)
{
   hx::Object *value = inExpr->runObject(ctx);
   #ifdef CPPIA_CHECKS_NULL
   if (!value && !ctx->breakContReturn && !ctx->exception)
      NullReference("Object", false);
   #endif
   return value;
}

#ifdef CPPIA_JIT
void genNullReferenceExceptionCheck(CppiaCompiler *compiler, const JitVal &reg);

static inline void genNotNull(CppiaCompiler *compiler, CppiaExpr *inExpr, const JitVal &inDest, ExprType inType)
{
   inExpr->genCode(compiler, inDest, inType);
   genNullReferenceExceptionCheck(compiler, inDest);
}
#endif
""",
    },
    {
        'issue': 12,
        'name': 'the same in jitted code',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   #ifdef HXCPP_CHECK_POINTER
   if (!nullException)""",
        'after': """   #ifdef CPPIA_CHECKS_NULL
   if (!nullException)""",
    },
    {
        'issue': 12,
        'name': 'a jitted write to a member of null, by its name',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """         object->genCode(compiler, objTemp, etObject);
         objSrc = objTemp;""",
        'after': """         genNotNull(compiler, object, objTemp, etObject);
         objSrc = objTemp;""",
    },
    {
        'issue': 12,
        'name': 'a jitted use of an element of null',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """      object->genCode(compiler, obj, etObject);

      if (crement==coNone && assign==aoNone)""",
        'after': """      genNotNull(compiler, object, obj, etObject);

      if (crement==coNone && assign==aoNone)""",
    },
    {
        'issue': 12,
        'name': 'the length of null in jitted code',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """      thisExpr->genCode(compiler,sJitTemp0,etObject);
      compiler->callNative((void *)getLen, sJitTemp0.as(jtPointer));""",
        'after': """      genNotNull(compiler,thisExpr,sJitTemp0,etObject);
      compiler->callNative((void *)getLen, sJitTemp0.as(jtPointer));""",
    },
    {
        'issue': 12,
        'name': 'a typed list that is null',
        'file': 'src/hx/cppia/ArrayBuiltin.cpp',
        'before': 'thisExpr->runObject(ctx)',
        'after': 'runNotNull(thisExpr, ctx)',
        'count': (50,),
    },
    {
        'issue': 12,
        'name': 'a typed list that is null in jitted code',
        'file': 'src/hx/cppia/ArrayBuiltin.cpp',
        'before': 'thisExpr->genCode(compiler, ',
        'after': 'genNotNull(compiler, thisExpr, ',
        'count': (27,),
    },
    {
        'issue': 12,
        'name': 'a list of anything that is null',
        'file': 'src/hx/cppia/ArrayVirtual.cpp',
        'before': 'thisExpr->runObject(ctx)',
        'after': 'runNotNull(thisExpr, ctx)',
        'count': (13, 15),
    },
    {
        'issue': 12,
        'name': 'a list of anything that is null in jitted code',
        'file': 'src/hx/cppia/ArrayVirtual.cpp',
        'before': 'thisExpr->genCode(compiler, ',
        'after': 'genNotNull(compiler, thisExpr, ',
        'count': (3,),
    },
    {
        'issue': 12,
        'name': 'the length of a list of anything that is null in jitted code',
        'file': 'src/hx/cppia/ArrayVirtual.cpp',
        'before': 'thisExpr->genCode(compiler,thisVal,etObject)',
        'after': 'genNotNull(compiler,thisExpr,thisVal,etObject)',
    },
    {
        'issue': 12,
        'name': 'a method of the host called on null',
        'file': 'include/hx/Scriptable.h',
        'before': """   #ifdef HXCPP_CHECK_POINTER
      if (inCheckPtr)""",
        'after': """   #if defined(HXCPP_CHECK_POINTER) || defined(HXCPP_CPPIA_CHECK_POINTER)
      if (inCheckPtr)""",
    },
    {
        'issue': 13,
        'name': 'two Ints of a Dynamic are added as Ints',
        'file': 'src/Dynamic.cpp',
        'before': """   int t2 = inRHS.mPtr ? inRHS.mPtr->__GetType() : vtNull;

   if ( (t1==vtInt || t1==vtFloat)  &&  (t2==vtInt || t2==vtFloat) )""",
        'after': """   int t2 = inRHS.mPtr ? inRHS.mPtr->__GetType() : vtNull;

   if (t1==vtInt && t2==vtInt)
      return Dynamic( mPtr->__ToInt() + inRHS.mPtr->__ToInt() );
   if ( (t1==vtInt || t1==vtFloat)  &&  (t2==vtInt || t2==vtFloat) )""",
    },
    {
        'issue': 13,
        'name': 'an Int is added to the Int of a Dynamic as an Int',
        'file': 'src/Dynamic.cpp',
        'before': """DYN_OP_ADD(float)
DYN_OP_ADD(int)
""",
        'after': """DYN_OP_ADD(float)

Dynamic Dynamic::operator+(const int &i) const
{
   int t = mPtr ? mPtr->__GetType() : vtNull;
   if (t==vtInt)
      return Dynamic( mPtr->__ToInt() + i );
   if (t==vtString)
      return Cast<String>() + String(i);
   return Cast<double>() + i;
}

""",
    },
    {
        'issue': 13,
        'name': 'a script adds two Ints as Ints where a Float is wanted',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   {
      Float lval = left->runFloat(ctx);
      BCR_CHECK;
      return lval + right->runFloat(ctx);""",
        'after': """   {
      if (type==etInt)
         return runInt(ctx);
      Float lval = left->runFloat(ctx);
      BCR_CHECK;
      return lval + right->runFloat(ctx);""",
    },
    {
        'issue': 13,
        'name': 'a script subtracts two Ints as Ints where a Float is wanted',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   {
      Float lval = left->runFloat(ctx);
      BCR_CHECK;
      return lval - right->runFloat(ctx);""",
        'after': """   {
      if (type==etInt)
         return runInt(ctx);
      Float lval = left->runFloat(ctx);
      BCR_CHECK;
      return lval - right->runFloat(ctx);""",
    },
    {
        'issue': 13,
        'name': 'a script multiplies two Ints as Ints where a Float is wanted',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   {
      Float lval = left->runFloat(ctx);
      BCR_CHECK;
      return lval * right->runFloat(ctx);""",
        'after': """   {
      if (type==etInt)
         return runInt(ctx);
      Float lval = left->runFloat(ctx);
      BCR_CHECK;
      return lval * right->runFloat(ctx);""",
    },
    {
        'issue': 13,
        'name': 'jitted code adds two Ints as Ints whatever is wanted',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """      else if (destType==etInt || (left->getType()==etInt && right->getType()==etInt && destType==etObject) )
      {
         JitTemp temp(compiler,jtInt);
         left->genCode(compiler,temp,etInt);
         right->genCode(compiler,sJitTemp0,etInt);
         if (destType==etObject)""",
        'after': """      else if (destType==etInt || (left->getType()==etInt && right->getType()==etInt) )
      {
         JitTemp temp(compiler,jtInt);
         left->genCode(compiler,temp,etInt);
         right->genCode(compiler,sJitTemp0,etInt);
         if (destType!=etInt)""",
    },
    {
        'issue': 13,
        'name': 'a script negates an Int as an Int',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   {
      return - value->runFloat(ctx);""",
        'after': """   {
      if (type==etInt)
         return runInt(ctx);
      return - value->runFloat(ctx);""",
    },
    {
        'issue': 13,
        'name': 'a script negates an Int as an Int where a Dynamic is wanted',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """   {
      return Dynamic(- value->runFloat(ctx)).mPtr;""",
        'after': """   {
      if (type==etInt)
         return Dynamic(runInt(ctx)).mPtr;
      return Dynamic(- value->runFloat(ctx)).mPtr;""",
    },
    {
        'issue': 13,
        'name': 'jitted code negates an Int as an Int whatever is wanted',
        'file': 'src/hx/cppia/Cppia.cpp',
        'before': """         compiler->negate(inDest, sJitTemp0.as(jtInt) );
      }
      else
      {""",
        'after': """         compiler->negate(inDest, sJitTemp0.as(jtInt) );
      }
      else if (type==etInt)
      {
         value->genCode(compiler, sJitTemp0.as(jtInt), etInt);
         compiler->negate(sJitTemp0.as(jtInt), sJitTemp0.as(jtInt) );
         compiler->convert(sJitTemp0, etInt, inDest, destType);
      }
      else
      {""",
    },
    {
        'issue': 13,
        'name': 'a Float beyond the Ints wraps as Std.int has it',
        'file': 'include/hx/StdLibs.h',
        'before': """HXCPP_EXTERN_CLASS_ATTRIBUTES int   __int__(double x);
HXCPP_EXTERN_CLASS_ATTRIBUTES bool  __hxcpp_same_closure(""",
        'after': """HXCPP_EXTERN_CLASS_ATTRIBUTES int   __int__(double x);
namespace hx
{
inline int DoubleToInt(double inValue)
{
   return inValue>=-2147483648.0 && inValue<2147483648.0 ? (int)inValue : __int__(inValue);
}
}
HXCPP_EXTERN_CLASS_ATTRIBUTES bool  __hxcpp_same_closure(""",
    },
    {
        'issue': 13,
        'name': 'the Float of a Dynamic, taken as an Int',
        'file': 'src/Dynamic.cpp',
        'before': """   int __GetType() const HXCPP_OVERRIDE { return vtFloat; }
   String toString() HXCPP_OVERRIDE { return String(mValue); }
   String __ToString() const HXCPP_OVERRIDE { return String(mValue); }
   double __ToDouble() const HXCPP_OVERRIDE { return mValue; }
   int __ToInt() const HXCPP_OVERRIDE { return (int)mValue; }""",
        'after': """   int __GetType() const HXCPP_OVERRIDE { return vtFloat; }
   String toString() HXCPP_OVERRIDE { return String(mValue); }
   String __ToString() const HXCPP_OVERRIDE { return String(mValue); }
   double __ToDouble() const HXCPP_OVERRIDE { return mValue; }
   int __ToInt() const HXCPP_OVERRIDE { return hx::DoubleToInt(mValue); }""",
        'others': [("""   virtual int __GetType() const { return vtFloat; }
   String toString() { return String(mValue); }
   String __ToString() const { return String(mValue); }
   double __ToDouble() const { return mValue; }
   int __ToInt() const { return (int)mValue; }""",
                    """   virtual int __GetType() const { return vtFloat; }
   String toString() { return String(mValue); }
   String __ToString() const { return String(mValue); }
   double __ToDouble() const { return mValue; }
   int __ToInt() const { return hx::DoubleToInt(mValue); }""")],
    },
    {
        'issue': 13,
        'name': 'the Float of a field, taken as an Int',
        'file': 'include/cpp/Variant.h',
        'before': """         return valInt;

      switch(type)
      {
         case typeDouble: return (int)valDouble;""",
        'after': """         return valInt;

      switch(type)
      {
         case typeDouble: return hx::DoubleToInt(valDouble);""",
        'others': [("""         return valInt;

      switch(type)
      {
         case typeDouble: return valDouble;""",
                    """         return valInt;

      switch(type)
      {
         case typeDouble: return ::hx::DoubleToInt(valDouble);""")],
    },
    {
        'issue': 13,
        'name': 'the Float of a script, taken as an Int',
        'file': 'src/hx/cppia/Cppia.h',
        'before': 'runInt(CppiaCtx *ctx)    { return runFloat(ctx); }',
        'after': 'runInt(CppiaCtx *ctx)    { return hx::DoubleToInt(runFloat(ctx)); }',
    },
    {
        'issue': 13,
        'name': "the Float of one of Haxe's own functions in a script, taken as an Int",
        'file': 'src/hx/cppia/GlobalBuiltin.cpp',
        'before': '{ return runFloat(ctx); }',
        'after': '{ return hx::DoubleToInt(runFloat(ctx)); }',
        'count': (4,),
    },
]


# Which HXCPP-ISSUES.md issues this script closes, derived rather than written down, so the two
# cannot disagree about what "covered" means.
COVERS = sorted({fix['issue'] for fix in FIXES})


def hxcpp_root(override):
    """Where hxcpp is, asked of haxelib unless it was given."""
    if override:
        return override

    try:
        out = subprocess.check_output(['haxelib', 'path', 'hxcpp'], stderr=subprocess.STDOUT)
    except Exception as e:
        sys.exit('could not run `haxelib path hxcpp`: %s\npass --path instead' % e)

    for line in out.decode('utf-8', 'replace').splitlines():
        line = line.strip()
        if line and not line.startswith('-') and os.path.isdir(line):
            return line

    sys.exit('`haxelib path hxcpp` named no directory; pass --path instead')


def library_name(root):
    """The haxelib name the checkout at root declares, or None when it declares none."""
    try:
        import json
        with open(os.path.join(root, 'haxelib.json'), 'rb') as f:
            return json.loads(f.read().decode('utf-8', 'replace')).get('name')
    except Exception:
        return None


def read(path):
    """The file as text, with its newline style remembered so writing back keeps it."""
    with open(path, 'rb') as f:
        raw = f.read()

    newline = '\r\n' if b'\r\n' in raw else '\n'
    return raw.decode('utf-8', 'replace').replace('\r\n', '\n'), newline


def write(path, text, newline):
    with open(path, 'wb') as f:
        f.write(text.replace('\n', newline).encode('utf-8'))


def parse(args):
    """The options, or an exit with what was wrong.

    Unknown arguments are refused rather than ignored, because every one of them means the opposite
    of what was asked: a mistyped `--revert` would apply, and a mistyped `--check` would write.
    """
    check = revert = False
    override = None
    rest = list(args)

    while rest:
        arg = rest.pop(0)

        if arg == '--check':
            check = True
        elif arg == '--revert':
            revert = True
        elif arg == '--path':
            if not rest:
                sys.exit('--path wants a directory after it')
            override = rest.pop(0)
        elif arg in ('-h', '--help'):
            print(__doc__.strip())
            sys.exit(0)
        else:
            sys.exit('no option called %r. Try --help.' % arg)

    return check, revert, override


def main():
    check, revert, override = parse(sys.argv[1:])

    root = hxcpp_root(override)
    print('hxcpp: %s' % root)

    # libhxcpp, the runtime hxScript asks for, carries every one of these fixes in code of its own,
    # so none of the texts below match it and there is nothing to do. That is the answer for
    # --check, --revert and an apply alike.
    if library_name(root) == 'libhxcpp':
        print('that is libhxcpp, which already carries the fixes for issue(s) %s. Nothing to do.'
              % ', '.join(str(n) for n in COVERS))
        sys.exit(0)
    print('fixes: %d, closing HXCPP-ISSUES.md issue(s) %s'
          % (len(FIXES), ', '.join(str(n) for n in COVERS)))

    # Text per file as it is being built up. Several fixes touch one file, so each has to be applied
    # to the running text rather than to what was on disk: computing each from the original and
    # writing them in turn means the last write throws the others away.
    working = {}
    changed = []
    already = 0

    for fix in FIXES:
        path = os.path.join(root, fix['file'].replace('/', os.sep))
        label = 'issue %d, %s' % (fix['issue'], fix['name'])

        if not os.path.isfile(path):
            sys.exit('  MISSING  %s\n           no %s under that hxcpp. Check --path names an hxcpp\n'
                     '           checkout rather than a project.\n%s'
                     % (label, fix['file'], FORK_HINT))

        if path not in working:
            working[path] = read(path)

        text, newline = working[path]
        wanted = fix.get('count', (1,))

        if any(own in text for own in fix.get('own', [])):
            print('  its own  %s' % label)
            already += 1
            continue

        before, after = next((pair for pair in [(fix['before'], fix['after'])] + fix.get('others', [])
                              if pair[0] in text or pair[1] in text), (fix['before'], fix['after']))
        want, have = (before, after) if revert else (after, before)

        if text.count(want) in wanted:
            print('  already  %s' % label)
            already += 1
            continue

        if have not in text:
            sys.exit('  NO MATCH %s\n           neither form is in %s. That hxcpp is a version this\n'
                     '           script has not been taught, and nothing has been written.\n%s'
                     % (label, fix['file'], FORK_HINT))

        if text.count(have) not in wanted:
            sys.exit('  AMBIGUOUS %s\n           %d places match in %s, expected %s.'
                     % (label, text.count(have), fix['file'], ' or '.join(str(n) for n in wanted)))

        working[path] = (text.replace(have, want), newline)
        changed.append((path, label))

    if not changed:
        print('nothing to do: all %d already %s' % (already, 'reverted' if revert else 'applied'))

        return 0

    if check:
        for _, label in changed:
            print('  would %s %s' % ('revert' if revert else 'apply', label))
        return 1

    for path in sorted(set(path for path, _ in changed)):
        text, newline = working[path]
        write(path, text, newline)

    for _, label in changed:
        print('  %s %s' % ('reverted' if revert else 'applied ', label))

    print('\n%d changed, %d already there.' % (len(changed), already))
    print('hxcpp compiles its runtime into each project, so anything built before this keeps the old')
    print('behaviour until it is rebuilt.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
