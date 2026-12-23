// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.effects
{
   import mmo.interfaces.IDispose;
   
   public interface IShootEffect extends IDispose
   {
      
      function shoot(param1:IShootEffectTarget, param2:IShootEffectTarget, param3:int = 1000) : void;
      
      function stop() : void;
   }
}

