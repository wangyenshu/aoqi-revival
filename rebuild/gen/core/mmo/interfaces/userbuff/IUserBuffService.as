// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userbuff
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IUserBuffService extends IInitService
   {
      
      function getUserBuffs() : Array;
      
      function switchUserBuff(param1:int, param2:Boolean) : void;
      
      function isUserBuffEffect(param1:UserBuff) : Boolean;
      
      function isUserBuffEffectByBuffId(param1:int) : Boolean;
      
      function getUserBuffIcon(param1:int, param2:Number, param3:Number, param4:Function = null) : Sprite;
      
      function showUserBuffEnd(param1:int) : void;
      
      function isFreeFullHp() : Boolean;
      
      function isOwnExperienceVipBuff() : Boolean;
      
      function isOwnExperienceBaiXingBuff() : Boolean;
   }
}

