// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.effects.target
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.shoot.effects.IShootEffectTarget;
   
   public class ShootForDisObj implements IShootEffectTarget, IDispose
   {
      
      private var _disObj:DisplayObject;
      
      public function ShootForDisObj(param1:DisplayObject)
      {
         super();
         this._disObj = param1;
      }
      
      public function get x() : Number
      {
         return this._disObj.x;
      }
      
      public function get y() : Number
      {
         return this._disObj.y;
      }
      
      public function dispose() : void
      {
         this._disObj = null;
      }
   }
}

