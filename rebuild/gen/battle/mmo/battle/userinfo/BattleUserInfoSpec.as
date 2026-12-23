// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.userinfo
{
   import flash.display.Sprite;
   import mmo.interfaces.material.clothes.AvatarInfo;
   
   internal class BattleUserInfoSpec implements IBattleUserInfo
   {
      
      private var _infoObj:Object;
      
      public function BattleUserInfoSpec(param1:Object)
      {
         super();
         this._infoObj = param1;
      }
      
      public function get userId() : int
      {
         return this._infoObj.userId == null ? 0 : int(this._infoObj.userId);
      }
      
      public function get userName() : String
      {
         return this._infoObj.userName == null ? "" : this._infoObj.userName;
      }
      
      public function get nickName() : String
      {
         return this._infoObj.nickName == null ? this.userName : this._infoObj.nickName;
      }
      
      public function getSkipAppearWaitSecond() : int
      {
         var _loc1_:Function = this._infoObj.getSkipAppearWaitSecond as Function;
         if(_loc1_ != null)
         {
            return _loc1_.apply(this._infoObj,[]);
         }
         var _loc2_:* = this._infoObj.skipAppearWaitSecond;
         if(_loc2_ is Number && isFinite(_loc2_) && _loc2_ >= 0 && _loc2_ <= int.MAX_VALUE && _loc2_ == Math.floor(_loc2_))
         {
            return _loc2_;
         }
         return 15;
      }
      
      public function getHeadIcon(param1:String, param2:int = 0, param3:Boolean = false, param4:Boolean = true, param5:Boolean = false, param6:Boolean = false, param7:int = -1, param8:String = null) : Sprite
      {
         var _loc10_:Sprite = null;
         var _loc9_:Function = this._infoObj.getHeadIcon as Function;
         if(_loc9_ != null)
         {
            _loc10_ = _loc9_.apply(this._infoObj,[param1,param2,param3,param4,param5,param6,param7,param8]) as Sprite;
            if(_loc10_ != null)
            {
               return _loc10_;
            }
         }
         return new Sprite();
      }
      
      public function getAvatarInfo(param1:String, param2:Function) : void
      {
         var _loc3_:Function = this._infoObj.getAvatarInfo as Function;
         if(_loc3_ != null)
         {
            _loc3_.apply(this._infoObj,[param1,param2]);
            return;
         }
         param2(new AvatarInfo());
      }
      
      public function getNickNameCardStr(param1:int, param2:Function) : void
      {
         var _loc3_:Function = this._infoObj.getNickNameCardStr as Function;
         if(_loc3_ != null)
         {
            _loc3_.apply(this._infoObj,[param1,param2]);
            return;
         }
         param2("");
      }
   }
}

