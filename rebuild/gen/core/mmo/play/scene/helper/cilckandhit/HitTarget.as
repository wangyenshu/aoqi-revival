// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.cilckandhit
{
   import flash.display.InteractiveObject;
   
   public class HitTarget
   {
      
      private var _target:InteractiveObject;
      
      private var _distance2:int;
      
      private var _walkToRegisterPoint:Boolean;
      
      public function HitTarget(param1:InteractiveObject, param2:Boolean, param3:int)
      {
         super();
         this._target = param1;
         this._distance2 = param3 * param3;
         this._walkToRegisterPoint = param2;
      }
      
      public function get target() : InteractiveObject
      {
         return this._target;
      }
      
      public function get distance2() : int
      {
         return this._distance2;
      }
      
      public function get walkToRegisterPoint() : Boolean
      {
         return this._walkToRegisterPoint;
      }
   }
}

