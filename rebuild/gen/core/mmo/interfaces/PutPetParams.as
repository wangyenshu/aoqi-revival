// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces
{
   public class PutPetParams
   {
      
      public var pets:Array;
      
      public var noPetFun:Function;
      
      public var filterFun:Function;
      
      public var exp:int;
      
      public function PutPetParams(param1:Array = null, param2:Function = null, param3:Function = null, param4:int = 0)
      {
         super();
         this.pets = param1;
         this.noPetFun = param2;
         this.filterFun = param3;
         this.exp = param4;
      }
   }
}

