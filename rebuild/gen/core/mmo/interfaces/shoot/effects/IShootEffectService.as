// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.effects
{
   import flash.geom.Point;
   import mmo.interfaces.IService;
   import mmo.interfaces.shoot.data.ShootInfo;
   
   public interface IShootEffectService extends IService
   {
      
      function shoot(param1:String, param2:int, param3:IShootEffectTarget, param4:ShootInfo, param5:Function = null, param6:* = null) : void;
      
      function collect(param1:String, param2:Point, param3:int, param4:int, param5:Function = null, param6:* = null) : void;
      
      function cancelCollect() : void;
   }
}

