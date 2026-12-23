// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlecardface
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.GlobalVariable;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.packer.TxtAutoScrollerProxy;
   import mmo.common.dialog.NewDialog;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialServiceEvent;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.battlecardface.BattleCardFace;
   import mmo.interfaces.material.battlecardface.IBattleCardFaceService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.ridepetcard.IRidePetCardService;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.pet.ride.IRideServiceV2;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class BattleCardFaceService extends AbstractMaterialService implements IBattleCardFaceService
   {
      
      private static const DEFAULT_CARD_FACE:int = 1;
      
      private static const CHOSEN_LIMIT:int = 3;
      
      private static const DATA:Object = {
         "1":new BattleCardFace(1,"默认奥奇形象","",1,"默认奥奇形象","","","A"),
         "2":new BattleCardFace(2,"逐宇星骰","btnNewAct_dicegame_showMainPanel",0,"逐宇星骰","NO.%s","","A"),
         "3":new BattleCardFace(3,"时来运转","btnNewAct_holidaygoldencard_showMainPanel",0,"时来运转","NO.%s","","A"),
         "4":new BattleCardFace(4,"月球之旅","btnNewAct_midautumnfestivalmarket_showMainPanel_6",0,"月球之旅","","","A"),
         "5":new BattleCardFace(5,"时间怪盗","btnNewAct_secretexploration_showMainPanel",0,"时间怪盗","NO.%s","","A"),
         "6":new BattleCardFace(6,"无命客","btnNewAct_holidaygoldencard_showMainPanel",0,"无命客","NO.%s","","A"),
         "7":new BattleCardFace(7,"暖迎新春","btnNewAct_horseyearjoygiftsall_showMainPanel_6",0,"暖迎新春","","","A"),
         "8":new BattleCardFace(8,"繁星夜行","btnNewAct_holidaygoldencard2026_showMainPanel",0,"繁星夜行","","","A"),
         "9":new BattleCardFace(9,"枕边蜜语","btnNewAct_holidaygoldencard2026_showMainPanel",0,"枕边蜜语","","","A"),
         "10":new BattleCardFace(10,"绝命准星","btnNewAct_midautumnnationaldaywelfare_showMainPanel_1",1,"绝命准星","NO.%s","","A")
      };
      
      private static const CHOSEN_UPDATED:String = "battlecardface_chosen_update";
      
      private var _chosenCardFaceIds:Array = [];
      
      private var _cardFaceData:Object = {};
      
      public function BattleCardFaceService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
         this.initUse();
         onInited();
      }
      
      private function initItems() : void
      {
         this.materialsMap = DATA;
      }
      
      private function onLoadData(param1:SocketClientEvent) : void
      {
         var _loc4_:int = 0;
         SocketClient.instance.removeEventListener("3_9_0",this.onLoadData);
         this._chosenCardFaceIds = [];
         var _loc2_:Array = param1.params["ids"];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = int(_loc2_[_loc3_]);
            this.pushChosen(_loc4_);
            _loc3_++;
         }
         this._chosenCardFaceIds.length == 0 && this._chosenCardFaceIds.push(DEFAULT_CARD_FACE);
         onInited();
      }
      
      private function pushChosen(param1:int) : void
      {
         if(param1 > 0 && this._chosenCardFaceIds.indexOf(param1) == -1)
         {
            this._chosenCardFaceIds.push(param1);
         }
      }
      
      private function initUse() : void
      {
         if(GlobalVariable.instance.getVar("3_9_0") == null)
         {
            SocketClient.instance.addEventListener("3_9_0",this.onLoadData);
            SocketClient.instance.sendXtMessage("MaterialExtension","3_9_0",null);
         }
         else
         {
            this.onLoadData(GlobalVariable.instance.getVar("3_9_0") as SocketClientEvent);
         }
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserMaterial = null;
         var _loc9_:String = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.BATTLE_CARD_FACE) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = 1;
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserMaterial(_loc7_,this.materialType,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
            _loc9_ = _loc3_.c;
            this._cardFaceData[_loc4_] = _loc9_;
         }
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.BATTLE_CARD_FACE;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      public function getAllCardFace() : Array
      {
         var _loc2_:BattleCardFace = null;
         var _loc1_:Array = [];
         for each(_loc2_ in DATA)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function showInContainer(param1:Sprite) : void
      {
         new BattleCardFaceGalleryPanel(param1).show();
      }
      
      public function setChooseCardFace(param1:int) : void
      {
         var _loc2_:Array = this._chosenCardFaceIds.concat();
         if(_loc2_.indexOf(param1) != -1)
         {
            _loc2_.splice(_loc2_.indexOf(param1),1);
         }
         else
         {
            if(_loc2_.length >= CHOSEN_LIMIT)
            {
               _loc2_.shift();
            }
            _loc2_.push(param1);
         }
         this.setUse(_loc2_);
      }
      
      private function setUse(param1:Array) : void
      {
         var onRes:Function = null;
         var setIds:Array = param1;
         onRes = function(param1:SocketClientEvent):void
         {
            var _loc2_:String = null;
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_8",onRes);
            if(param1.params.r != 1)
            {
               _loc2_ = "设置失败:" + param1.params.r;
               NewDialog.showFailMessage(_loc2_);
            }
            else
            {
               after();
            }
         };
         var after:Function = function():void
         {
            _chosenCardFaceIds = setIds.length > 0 ? setIds : [DEFAULT_CARD_FACE];
            CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(CHOSEN_UPDATED,{}));
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener("3_1_8",onRes);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_8",{"ids":setIds});
      }
      
      public function isCardFaceChosen(param1:int) : Boolean
      {
         return this._chosenCardFaceIds.indexOf(param1) != -1;
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):void
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:BattleCardFaceCreator = new BattleCardFaceCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:BattleCardFaceCreator = new BattleCardFaceCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:BattleCardFaceCreator = new BattleCardFaceCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
      
      private function setupAvatar(param1:String, param2:Function, param3:AvatarInfo = null) : void
      {
         var _rideV2Svc:IRideServiceV2 = null;
         var _ridePetCardSvc:IRidePetCardService = null;
         var isLeft:Boolean = false;
         var clothesService:IClothesService = null;
         var playerName:String = param1;
         var callback:Function = param2;
         var avatarInfo:AvatarInfo = param3;
         _rideV2Svc = ServiceContainer.getService(IRideService);
         _ridePetCardSvc = ServiceContainer.getService(IRidePetCardService);
         isLeft = playerName == UserInfo.nickName;
         var self:BattleCardFaceService = this;
         var onGetAvatarInfo:Function = function(param1:AvatarInfo):void
         {
            var avatarService:IAvatarService = null;
            var avatar:Sprite = null;
            var avatarInfo:AvatarInfo = param1;
            if(avatarInfo.getClothes().length == 0)
            {
               callback.apply(null,[null]);
            }
            else
            {
               avatarService = ServiceContainer.getService(IAvatarService);
               avatar = avatarService.getFullAvatar(100,100,avatarInfo,true,!isLeft,false,function():void
               {
                  var ridePetCard:* = undefined;
                  var domain:* = undefined;
                  var view:* = undefined;
                  var onGetView:Function = null;
                  if(playerName == UserInfo.nickName)
                  {
                     if(_rideV2Svc.ridingPetId > 0)
                     {
                        onGetView = function(param1:MaterialServiceEvent):void
                        {
                           if(param1.id != ridePetCard.materialId || param1.materialType != MaterialTypes.RIDE_PET_CARD)
                           {
                              return;
                           }
                           view.removeEventListener(MaterialServiceEvent.onGetView,onGetView);
                        };
                        ridePetCard = _rideV2Svc.getRidePetCardInfoByOwnId(_rideV2Svc.ridingPetId);
                        view = _ridePetCardSvc.getView(ridePetCard.materialId,120,120,false,domain);
                        view.addEventListener(MaterialServiceEvent.onGetView,onGetView);
                        view.startLoad();
                     }
                  }
                  if(callback != null)
                  {
                     callback.apply(null,[avatar]);
                  }
               });
            }
         };
         if(avatarInfo != null)
         {
            onGetAvatarInfo(avatarInfo);
         }
         else
         {
            clothesService = ServiceContainer.getService(IClothesService);
            clothesService.getOthersAvatarInfo("",onGetAvatarInfo,playerName);
         }
      }
      
      public function loadCardFaceRes(param1:int, param2:Object, param3:Function, param4:ApplicationDomain) : void
      {
         var id:int;
         var url:String;
         var cls:String;
         var view:Sprite;
         var extData:* = undefined;
         var onGetViewRes:Function = null;
         var avatarInfo:AvatarInfo = null;
         var self:BattleCardFaceService = null;
         var cardFaceId:int = param1;
         var extDataX:Object = param2;
         var callback:Function = param3;
         var domain:ApplicationDomain = param4;
         onGetViewRes = function(param1:Sprite):void
         {
            var _loc2_:BattleCardFace = null;
            var _loc3_:String = null;
            if(callback != null)
            {
               param1.x = -param1.width / 2;
               param1.y = -param1.height / 2 - 125;
               _loc2_ = getCardFaceDefine(cardFaceId);
               _loc3_ = Boolean(extData.hasOwnProperty("v")) && Boolean(extData["v"]) ? extData["v"] : "";
               param1["txtValue"] && TxtAutoScrollerProxy.instance.setText(param1["txtValue"],_loc3_ + "");
               param1["txtPlayerName"] && TxtAutoScrollerProxy.instance.setText(param1["txtPlayerName"],extData["playerName"] + "");
               param1["spValue"] && (param1["spValue"].visible = extData.hasOwnProperty("v") && extData["v"] && extData["v"] != "");
               callback.apply(null,[cardFaceId,param1,domain]);
            }
         };
         extData = extDataX;
         if(cardFaceId == DEFAULT_CARD_FACE)
         {
            avatarInfo = extData["avatarInfo"] as AvatarInfo;
            if(Boolean(extData.hasOwnProperty("playerName")))
            {
               self = this;
               this.setupAvatar(extData["playerName"],function(param1:Sprite):void
               {
                  callback.apply(null,[cardFaceId,param1,domain]);
               },avatarInfo);
            }
            else
            {
               callback.apply(null,[cardFaceId,null,domain]);
            }
            return;
         }
         id = cardFaceId;
         domain == null && (domain = ApplicationDomainGetter.getTempDomain());
         url = "battlecardface/cardface_" + id;
         cls = "mmo.battlecardface.CardFace_" + id;
         view = InstanceUtil.getInstance(cls,domain);
         if(view != null)
         {
            onGetViewRes(view);
         }
         else
         {
            ResScheduler.getResource(url,onGetViewRes,cls,null,null,ResPriority.NORMAL,false,domain);
         }
      }
      
      public function getCardFaceData(param1:int) : Object
      {
         return this._cardFaceData[param1];
      }
      
      private function getCardFaceDefine(param1:int) : BattleCardFace
      {
         return DATA[param1];
      }
      
      public function hasObtained(param1:int) : Boolean
      {
         if(param1 == DEFAULT_CARD_FACE)
         {
            return true;
         }
         return Boolean(this.getMyMaterialById(param1)) && this.getMyMaterialById(param1).quantity > 0;
      }
   }
}

