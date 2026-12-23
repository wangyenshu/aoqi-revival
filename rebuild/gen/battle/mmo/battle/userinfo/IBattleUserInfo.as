// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.userinfo
{
   import flash.display.Sprite;
   
   public interface IBattleUserInfo
   {
      
      function get userId() : int;
      
      function get userName() : String;
      
      function get nickName() : String;
      
      function getSkipAppearWaitSecond() : int;
      
      function getHeadIcon(param1:String, param2:int = 0, param3:Boolean = false, param4:Boolean = true, param5:Boolean = false, param6:Boolean = false, param7:int = -1, param8:String = null) : Sprite;
      
      function getAvatarInfo(param1:String, param2:Function) : void;
      
      function getNickNameCardStr(param1:int, param2:Function) : void;
   }
}

