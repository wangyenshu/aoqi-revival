// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.hurlant.util
{
   import flash.net.LocalConnection;
   import flash.system.System;
   
   public class Memory
   {
      
      public function Memory()
      {
         super();
      }
      
      public static function gc() : void
      {
         try
         {
            new LocalConnection().connect("foo");
            new LocalConnection().connect("foo");
         }
         catch(e:*)
         {
         }
      }
      
      public static function get used() : uint
      {
         return System.totalMemory;
      }
   }
}

