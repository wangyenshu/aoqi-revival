// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes
{
   import flash.profiler.*;
   import flash.utils.*;
   import mmo.loader.encryptBytes.kernel.*;
   import mmo.loader.encryptBytes.vfs.*;
   import flash.utils.*;
   import mmo.loader.encryptBytes.*;
   import mmo.loader.encryptBytes.kernel.*;
   import mmo.loader.encryptBytes.vfs.*;

   public class CModule
   {
      public static var recordFixups:Boolean = false;
      public static var regsInitted:Boolean = false;
      internal static var preppedForThreadedExec:Boolean = false;
      internal static var explicitlyInittedAllModules:Boolean = false;
      protected static var text:int = -268435456;
      public static var rootSprite:Object;
      public static var activeConsole:Object;
      protected static var weakResolvers:Vector.<Function>;
      internal static var modThunks:*;
      protected static var scratchBA:*;
      protected static var modules:Vector.<CModule>;
      public var oncep:int;
      public function CModule(param1:Object, param2:Function, param3:Array, param4:String)
      {
         
      }
      public static function get ram() : *
      {
         return null;
      }
      public static function get throwWhenOutOfMemory() : Boolean
      {
         return false;
      }
      public static function set throwWhenOutOfMemory(param1:Boolean) : void
      {
         
      }
      public static function get canUseWorkers() : Boolean
      {
         return false;
      }
      public static function resolveWeaks(param1:Function) : void
      {
         
      }
      public static function runningAsWorker() : Boolean
      {
         return false;
      }
      public static function getPublicSymbol(param1:String) : int
      {
         return 0;
      }
      public static function getSymsUsingMD() : Array
      {
         return null;
      }
      public static function prepForThreadedExec() : void
      {
         
      }
      public static function explicitlyInitAllModules() : void
      {
         
      }
      internal static function makeThunk(param1:String, param2:*, param3:int, param4:int, param5:int) : Function
      {
         return null;
      }
      public static function allocFunPtrs(param1:String, param2:int, param3:int) : int
      {
         return 0;
      }
      public static function allocTextSect(param1:String, param2:String, param3:int) : int
      {
         return 0;
      }
      public static function allocDataSect(param1:String, param2:String, param3:int, param4:int) : int
      {
         return 0;
      }
      public static function describeType(param1:*) : XML
      {
         return null;
      }
      public static function write8(param1:int, param2:int) : void
      {
         
      }
      public static function write16(param1:int, param2:int) : void
      {
         
      }
      public static function write32(param1:int, param2:int) : void
      {
         
      }
      public static function writeFloat(param1:int, param2:Number) : void
      {
         
      }
      public static function writeDouble(param1:int, param2:Number) : void
      {
         
      }
      public static function writeBytes(param1:int, param2:uint, param3:*) : void
      {
         
      }
      public static function read8(param1:int) : int
      {
         return 0;
      }
      public static function read16(param1:int) : int
      {
         return 0;
      }
      public static function read32(param1:int) : int
      {
         return 0;
      }
      public static function readFloat(param1:int) : Number
      {
         return 0;
      }
      public static function readDouble(param1:int) : Number
      {
         return 0;
      }
      public static function readBytes(param1:int, param2:uint, param3:*) : void
      {
         
      }
      public static function push32(param1:int) : void
      {
         
      }
      public static function pop32() : int
      {
         return 0;
      }
      public static function malloc(param1:int) : int
      {
         return 0;
      }
      public static function free(param1:int) : void
      {
         
      }
      public static function alloca(param1:int) : int
      {
         return 0;
      }
      public static function writeString(param1:int, param2:String) : int
      {
         return 0;
      }
      public static function readString(param1:int, param2:int) : String
      {
         return null;
      }
      public static function writeLatin1String(param1:int, param2:String) : int
      {
         return 0;
      }
      public static function readLatin1String(param1:int, param2:int) : String
      {
         return null;
      }
      public static function readIntVector(param1:int, param2:int) : Vector.<int>
      {
         return null;
      }
      public static function writeIntVector(param1:int, param2:Vector.<int>) : void
      {
         
      }
      public static function mallocString(param1:String) : int
      {
         return 0;
      }
      public static function allocaString(param1:String) : int
      {
         return 0;
      }
      public static function mallocLatin1String(param1:String) : int
      {
         return 0;
      }
      public static function allocaLatin1String(param1:String) : int
      {
         return 0;
      }
      public static function regFun(param1:int, param2:Function) : void
      {
         
      }
      public static function callI(param1:int, param2:Vector.<int>, param3:int = 0, param4:Boolean = false) : int
      {
         return 0;
      }
      public static function callN(param1:int, param2:Vector.<int>, param3:int = 0, param4:Boolean = false) : Number
      {
         return 0;
      }
      public static function regModule(param1:Object, param2:Function, param3:Array, param4:String) : CModule
      {
         return null;
      }
      public static function getModuleByPackage(param1:String) : CModule
      {
         return null;
      }
      public static function getModuleVector() : Vector.<CModule>
      {
         return null;
      }
      public static function sendMetric(param1:String, param2:*) : void
      {
         
      }
      public static function sendSpanMetric(param1:String, param2:Number, param3:* = null) : void
      {
         
      }
      public static function get kernel() : Object
      {
         return null;
      }
      public static function set kernel(param1:Object) : void
      {
         
      }
      public static function get vfs() : *
      {
         return null;
      }
      public static function set vfs(param1:*) : void
      {
         
      }
      public static function runCtors() : void
      {
         
      }
      public static function runDtors() : void
      {
         
      }
      public static function serviceUIRequests() : void
      {
         
      }
      public static function start(param1:Object, param2:Vector.<String>, param3:Vector.<String>, param4:Boolean = true) : int
      {
         return 0;
      }
      public static function startAsync(param1:Object = null, param2:Vector.<String> = null, param3:Vector.<String> = null, param4:Boolean = true) : void
      {
         
      }
      public static function startBackground(param1:Object = null, param2:Vector.<String> = null, param3:Vector.<String> = null, param4:int = 65536) : void
      {
         
      }
      public function once(param1:Function, ... rest) : void
      {
         
      }
      public function fixup32(param1:int, param2:int) : void
      {
         
      }
      public function fixup16(param1:int, param2:int) : void
      {
         
      }
      public function fixup8(param1:int, param2:int) : void
      {
         
      }
      public function getFixups() : Vector.<int>
      {
         return null;
      }
      public function getSections() : Object
      {
         return null;
      }
      public function getSymsUsingMD() : Array
      {
         return null;
      }
      public function notifyInit(param1:Object) : void
      {
         
      }
      public function getScript() : Object
      {
         return null;
      }
      public function getPublicSym(param1:String) : int
      {
         return 0;
      }
      public function runCtors() : void
      {
         
      }
      public function runDtors() : void
      {
         
      }
   }
}
