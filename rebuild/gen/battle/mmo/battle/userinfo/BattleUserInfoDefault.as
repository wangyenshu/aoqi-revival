// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.userinfo
{
   import com.adobe.utils.StringUtil;
   import flash.display.Sprite;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.nicknamecard.INickNameCard;
   import mmo.interfaces.user.IUserNameManager;
   import mmo.interfaces.vip.IVipService;
   
   internal class BattleUserInfoDefault implements IBattleUserInfo
   {
      
      public function BattleUserInfoDefault()
      {
         super();
      }
      
      public function get userId() : int
      {
         return UserInfo.userId;
      }
      
      public function get userName() : String
      {
         var userName:String = null;
         try
         {
            userName = SocketClient.instance.myUserName;
         }
         catch(error:Error)
         {
            userName = UserInfo.userName;
         }
         return userName;
      }
      
      public function get nickName() : String
      {
         var _loc1_:IUserNameManager = ServiceContainer.getService(IUserNameManager) as IUserNameManager;
         return _loc1_.getNickName(this.userName);
      }
      
      public function getSkipAppearWaitSecond() : int
      {
         var _loc2_:int = 0;
         var _loc1_:IVipService = ServiceContainer.getService(IVipService) as IVipService;
         if(Boolean(_loc1_.isBaixingHuiyuan) || Boolean(_loc1_.isExperienceBaixing))
         {
            _loc2_ = Math.max(_loc1_.curBaixingTitleIdx,_loc1_.curExperienceBaixingLv);
            if(_loc2_ >= 3)
            {
               return 3;
            }
            if(_loc2_ >= 2)
            {
               return 6;
            }
            if(_loc2_ >= 1)
            {
               return 8;
            }
         }
         if(_loc1_.isVip())
         {
            return 10;
         }
         return 15;
      }
      
      public function getHeadIcon(param1:String, param2:int = 0, param3:Boolean = false, param4:Boolean = true, param5:Boolean = false, param6:Boolean = false, param7:int = -1, param8:String = null) : Sprite
      {
         var _loc9_:IAvatarService = ServiceContainer.getService(IAvatarService) as IAvatarService;
         if(StringUtil.isNullOrEmpty(param8))
         {
            return _loc9_.getHeadIcon(null,param1,param2,param3,param4,param5,param6,param7);
         }
         var _loc10_:AvatarInfo = new AvatarInfo();
         _loc10_.setAvatarInfoWithString(param8);
         return _loc9_.getHeadIconByAvtarInfo(_loc10_,param2,param3,param4,param5,param6,param7);
      }
      
      public function getAvatarInfo(param1:String, param2:Function) : void
      {
         var _loc3_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         _loc3_.getOthersAvatarInfo("",param2,param1);
      }
      
      public function getNickNameCardStr(param1:int, param2:Function) : void
      {
         var _loc3_:INickNameCard = ServiceContainer.getService(INickNameCard) as INickNameCard;
         _loc3_.getNickNameCardStrByUserId(param1,param2);
      }
   }
}

