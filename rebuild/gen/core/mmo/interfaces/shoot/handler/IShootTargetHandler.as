// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.handler
{
   import mmo.interfaces.IDispose;
   import mmo.interfaces.shoot.data.ShootInfo;
   import mmo.interfaces.shoot.data.TargetInfo;
   import mmo.interfaces.shoot.effects.IShootEffectTarget;
   
   public interface IShootTargetHandler extends IDispose
   {
      
      function validateShoot() : Boolean;
      
      function validateHit(param1:ShootInfo) : Boolean;
      
      function onBump(param1:ShootInfo, param2:Boolean) : IShootEffectTarget;
      
      function get targetInfo() : TargetInfo;
      
      function refreshEffect(param1:Array, param2:int, param3:Array) : void;
   }
}

