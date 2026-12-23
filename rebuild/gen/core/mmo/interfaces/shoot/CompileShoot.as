// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot
{
   import mmo.interfaces.shoot.data.ShootInfo;
   import mmo.interfaces.shoot.data.ShootTargetEffectTypes;
   import mmo.interfaces.shoot.data.ShootTargetTypes;
   import mmo.interfaces.shoot.data.TargetInfo;
   import mmo.interfaces.shoot.effects.IShootEffect;
   import mmo.interfaces.shoot.effects.IShootEffectTarget;
   import mmo.interfaces.shoot.effects.ShootEffectTypes;
   import mmo.interfaces.shoot.effects.target.ShootForDisObj;
   import mmo.interfaces.shoot.effects.target.ShootForPoint;
   import mmo.interfaces.shoot.handler.IShootTargetHandler;
   
   public class CompileShoot
   {
      
      public function CompileShoot()
      {
         super();
      }
      
      public static function compileMe() : void
      {
         var _loc1_:ShootServiceEvent = null;
         var _loc2_:IMoveableTarget = null;
         var _loc3_:ShootInfo = null;
         var _loc4_:TargetInfo = null;
         var _loc5_:ShootTargetTypes = null;
         var _loc6_:ShootTargetEffectTypes = null;
         var _loc7_:IShootTargetHandler = null;
         var _loc8_:IShootEffect = null;
         var _loc9_:IShootEffectTarget = null;
         var _loc10_:ShootEffectTypes = null;
         var _loc11_:ShootForDisObj = null;
         var _loc12_:ShootForPoint = null;
      }
   }
}

