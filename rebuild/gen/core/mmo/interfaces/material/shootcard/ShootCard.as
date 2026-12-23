// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.shootcard
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class ShootCard extends Material
   {
      
      private var _targetEffect:int;
      
      private var _duration:int;
      
      private var _shootEffect:int;
      
      public function ShootCard(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:Boolean, param9:int, param10:String = "")
      {
         super(param1,MaterialTypes.SHOOT_CARD,param2,0,param7,false,param3,param8,param9,param10);
         this._targetEffect = param5;
         this._duration = param6;
         this._shootEffect = param4;
      }
      
      public function get targetEffect() : int
      {
         return this._targetEffect;
      }
      
      public function get duration() : int
      {
         return this._duration;
      }
      
      public function get shootEffect() : int
      {
         return this._shootEffect;
      }
   }
}

