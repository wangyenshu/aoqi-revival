// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.effects.target
{
   import mmo.interfaces.shoot.effects.IShootEffectTarget;
   
   public class ShootForPoint implements IShootEffectTarget
   {
      
      private var _x:Number;
      
      private var _y:Number;
      
      public function ShootForPoint(param1:Number = 0, param2:Number = 0)
      {
         super();
         this._x = param1;
         this._y = param2;
      }
      
      public function get x() : Number
      {
         return this._x;
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function dispose() : void
      {
      }
   }
}

