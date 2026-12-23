// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.act
{
   import com.adobe.utils.StringUtil;
   import com.greensock.TweenLite;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.MovieHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.helper.ActUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.buddy.IBuddyService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.perfect.IPerfectService;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.prettyimpress.IPrettyImpressService;
   import mmo.interfaces.superstar.ISuperStarService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.usercard.IUserCardService;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.player.PlayerManager;
   
   public class ActHjUtil
   {
      
      public static const SpecEqStartId:int = 12;
      
      public function ActHjUtil()
      {
         super();
      }
      
      public static function isChinaTaiwan() : Boolean
      {
         return ActUtil.isChinaTaiwan();
      }
      
      public static function isDebug() : Boolean
      {
         return ActUtil.isDebug();
      }
      
      public static function getNewChangeSetId() : int
      {
         return ActUtil.getNewChangeSetId();
      }
      
      public static function showBonus(param1:int, param2:Function = null, param3:Boolean = true) : void
      {
         ActUtil.showBonus(param1,param2,param3);
      }
      
      public static function setText(param1:TextField, param2:*) : void
      {
         InteractUtil.setText(param1,param2);
      }
      
      public static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         ActUtil.applyCallback(param1,param2,param3);
      }
      
      public static function isVeryTiredWithTips() : Boolean
      {
         return ActUtil.isVeryTiredWithTips();
      }
      
      public static function closeAll() : void
      {
         ActUtil.closeAll();
      }
      
      public static function refreshProgressBarByConfig(param1:MovieClip, param2:int, param3:Array, param4:Array) : void
      {
         if(param1 == null)
         {
            return;
         }
         var _loc5_:int = int(ActUtil.getProgressBarFrameByConfig(param2,param3,param4));
         param1.gotoAndStop(_loc5_);
      }
      
      public static function showStrengthenPetPanel(param1:int) : void
      {
         ActUtil.showPetStrengthenPanel(param1);
      }
      
      public static function showPerferPanel(param1:int) : void
      {
         var configid:int = param1;
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IPerfectService,function(param1:IPerfectService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showPerfectMainPanelByConfig(configid);
         });
      }
      
      public static function putAndGetSkin(param1:int, param2:Function = null) : void
      {
         applyCallback(param2);
      }
      
      public static function showSkinShare(param1:int, param2:Function = null) : void
      {
         ActUtil.showSkinShare(param1,param2);
      }
      
      public static function showSkinEffect(param1:int, param2:Function = null) : void
      {
         ActUtil.showSkinEffect(param1,param2);
      }
      
      public static function showPetcollection() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.instance.tryGetService(IPetCollection,function(param1:IPetCollection, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showPetCollectionPanel();
         });
      }
      
      public static function playCommonMov(param1:String, param2:String, param3:ApplicationDomain, param4:Function, param5:Number = 0, param6:Number = 0, param7:Boolean = true) : void
      {
         var url:String = param1;
         var cls:String = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         var x:Number = param5;
         var y:Number = param6;
         var needChangeLayer:Boolean = param7;
         getRes(url,cls,domain,function(param1:MovieClip):void
         {
            interactHelper.playMovie(param1,callback,true,x,y,false);
         });
      }
      
      public static function playCommonComic(param1:String, param2:String, param3:ApplicationDomain, param4:Function, param5:Number = 0, param6:Number = 0) : void
      {
         var url:String = param1;
         var cls:String = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         var x:Number = param5;
         var y:Number = param6;
         getRes(url,cls,domain,function(param1:MovieClip):void
         {
            var _loc2_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
            _loc2_.playComic(param1,callback,x,y);
         });
      }
      
      public static function getRes(param1:String, param2:String, param3:ApplicationDomain, param4:Function) : void
      {
         LoadResUtil.getResInDomian(param1,param2,param4,param3);
      }
      
      public static function get interactHelper() : IInteractHelper
      {
         return ActUtil.interactHelper;
      }
      
      public static function setAvatarFull(param1:Sprite, param2:String, param3:Number = 100, param4:Number = 100, param5:Boolean = true) : void
      {
         var _loc8_:AvatarInfo = null;
         var _loc6_:IAvatarService = ServiceContainer.getService(IAvatarService);
         var _loc7_:IClothesService = ServiceContainer.getService(IClothesService);
         _loc8_ = new AvatarInfo();
         _loc8_.setAvatarInfoWithString(param2);
         DisplayUtil.clearContainer(param1);
         param1.addChild(_loc6_.getFullAvatar(param3,param4,_loc8_,param5));
      }
      
      public static function setAvatarHeadIcon(param1:Sprite, param2:String = null, param3:String = null, param4:Number = 100, param5:int = -1) : void
      {
         if(Boolean(StringUtil.isNullOrEmpty(param2)) && Boolean(StringUtil.isNullOrEmpty(param3)))
         {
            return;
         }
         var _loc6_:IAvatarService = ServiceContainer.getService(IAvatarService);
         DisplayUtil.clearContainer(param1);
         param1.addChild(_loc6_.getHeadIcon(param2,param3,param4,true,true,true,true,param5));
      }
      
      public static function setAvartarHalfHeadByClothes(param1:Sprite, param2:String) : void
      {
         var _loc3_:IAvatarService = ServiceContainer.getService(IAvatarService);
         DisplayUtil.clearContainer(param1);
         var _loc4_:AvatarInfo = new AvatarInfo();
         _loc4_.setAvatarInfoWithString(param2);
         param1.addChild(_loc3_.getHeadIconByAvtarInfo(_loc4_));
      }
      
      public static function showUserCard(param1:String) : void
      {
         var nickName:String = param1;
         if(StringUtil.isNullOrEmpty(nickName))
         {
            return;
         }
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IUserCardService,function onGetService(param1:IUserCardService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showUserCardByNickname(nickName);
         });
      }
      
      public static function showUserCardBuyDuoDuoId(param1:String) : void
      {
         var strDuoDuoId:String = param1;
         if(StringUtil.isNullOrEmpty(strDuoDuoId))
         {
            return;
         }
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IUserCardService,function onGetService(param1:IUserCardService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showUserCardByUsername(strDuoDuoId);
         });
      }
      
      public static function addFriend(param1:String) : void
      {
         var _loc2_:IBuddyService = ServiceContainer.getService(IBuddyService) as IBuddyService;
         if(_loc2_.isBuddy(param1))
         {
            NewDialog.showFailMessage("该用户已经是你的好友。");
            return;
         }
         if(_loc2_.isBlock(param1))
         {
            _loc2_.setBuddyBlockStatus(param1,false);
         }
         if(param1 == PlayerManager.getInstance().myPlayer.getName())
         {
            NewDialog.showFailMessage("不能添加自己为好友哦！");
            return;
         }
         _loc2_.sendAddBuddyRequest(param1);
      }
      
      public static function showFlowerPanel(param1:String) : void
      {
         var _loc2_:ISuperStarService = ServiceContainer.getService(ISuperStarService);
         _loc2_.showFlowerWorkShop(param1);
      }
      
      public static function showImpressPanel(param1:String) : void
      {
         var _loc2_:IPrettyImpressService = ServiceContainer.getService(IPrettyImpressService);
         _loc2_.openSetImpressPanel(param1);
      }
      
      public static function get taskHelper() : ITaskHelper
      {
         return ActUtil.taskHelper;
      }
      
      public static function getMyGold() : int
      {
         return ActUtil.getMyGold();
      }
      
      public static function getMyDiamond() : int
      {
         return ActUtil.getMyDiamond();
      }
      
      public static function playLotteryMovieByLabel(param1:MovieClip, param2:String, param3:Function = null, param4:Boolean = true, param5:Boolean = true, param6:Number = 0.1) : int
      {
         var frame:int;
         var mcMovie:MovieClip = param1;
         var targetLabel:String = param2;
         var callBack:Function = param3;
         var needAutoHide:Boolean = param4;
         var lockScreen:Boolean = param5;
         var delayCallSecond:Number = param6;
         if(lockScreen)
         {
            taskHelper.lockScreen(true);
         }
         frame = int(MovieHelper.playLotteryMovieByLabel(mcMovie,targetLabel,function():*
         {
            if(lockScreen)
            {
               taskHelper.lockScreen(false);
            }
            applyCallback(callBack);
         },needAutoHide,delayCallSecond));
         return frame;
      }
      
      public static function playLotteryMovieByLabel2(param1:MovieClip, param2:String, param3:Function = null, param4:Boolean = true, param5:Boolean = true, param6:Number = 0.1) : int
      {
         var frame:int = 0;
         var mcMovie:MovieClip = param1;
         var targetLabel:String = param2;
         var callBack:Function = param3;
         var needAutoHide:Boolean = param4;
         var lockScreen:Boolean = param5;
         var delayCallSecond:Number = param6;
         if(mcMovie == null)
         {
            applyCallback(callBack);
            return -1;
         }
         if(lockScreen)
         {
            taskHelper.lockScreen(true);
         }
         mcMovie.visible = true;
         frame = getFrameByLabel(mcMovie,targetLabel);
         if(frame < 0)
         {
            frame = mcMovie.totalFrames;
         }
         frame -= 1;
         mcMovie.addFrameScript(frame,function():*
         {
            mcMovie.stop();
            mcMovie.addFrameScript(frame,null);
            TweenLite.delayedCall(delayCallSecond,function():*
            {
               if(needAutoHide)
               {
                  mcMovie.visible = false;
               }
               if(lockScreen)
               {
                  taskHelper.lockScreen(false);
               }
               applyCallback(callBack);
            });
         });
         mcMovie.gotoAndPlay(2);
         return frame;
      }
      
      public static function getFrameByLabel(param1:MovieClip, param2:String) : int
      {
         return ActUtil.getFrameByLabel(param1,param2);
      }
      
      public static function playMovieCallBackWithLabel(param1:MovieClip, param2:String, param3:Function = null, param4:Boolean = false) : int
      {
         return MovieHelper.playMovieCallBackWithLabel(param1,param2,param3,param4);
      }
      
      public static function setBi(param1:int) : void
      {
         ActUtil.setBi(param1);
      }
   }
}

