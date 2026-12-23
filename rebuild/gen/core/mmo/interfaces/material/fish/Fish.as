// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fish
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class Fish extends Material
   {
      
      private var _fishHookType:int;
      
      private var _rate:int;
      
      private var _experience:int;
      
      private var _fishType:int;
      
      public function Fish(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:Boolean, param9:int, param10:int, param11:Boolean, param12:int, param13:String)
      {
         super(param1,MaterialTypes.FISH,param2,param10,param9,param11,param12,param8,param7,param13);
         this._fishHookType = param3;
         this._rate = param4;
         this._experience = param5;
         this._fishType = param6;
      }
      
      public function get fishHookType() : int
      {
         return this._fishHookType;
      }
      
      public function get rate() : int
      {
         return this._rate;
      }
      
      public function get experience() : int
      {
         return this._experience;
      }
      
      public function get fishType() : int
      {
         return this._fishType;
      }
      
      private function compile() : void
      {
         var _loc1_:FishTypes = null;
         var _loc2_:FishCombination = null;
      }
   }
}

