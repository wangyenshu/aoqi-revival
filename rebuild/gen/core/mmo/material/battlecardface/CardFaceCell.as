// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlecardface
{
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.dt.redisrank.render.NormalCellRenderer;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.material.MaterialServiceEvent;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.battlecardface.BattleCardFace;
   import mmo.interfaces.material.battlecardface.IBattleCardFaceService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.ridepetcard.IRidePetCardService;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.pet.ride.IRideServiceV2;
   import mmo.play.dialog.InteractUtil;
   
   internal class CardFaceCell extends NormalCellRenderer
   {
      
      private var _svc:IBattleCardFaceService = ServiceContainer.getService(IBattleCardFaceService);
      
      public function CardFaceCell(param1:*)
      {
         super(param1);
      }
      
      private function get asCardFace() : BattleCardFace
      {
         return _data as BattleCardFace;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["mcCheckbox"] = function():void
         {
            _svc.setChooseCardFace(asCardFace.id);
         };
         map["btnGet"] = function():void
         {
            if(asCardFace.isOnline)
            {
               ActUtil.closeAll();
               InteractUtil.handleAoqiNormalStr(asCardFace.linkObtain);
            }
         };
      }
      
      override protected function setWhenDataNotEmpty() : void
      {
         super.setWhenDataNotEmpty();
         DisplayUtil.clearContainer(_setResPacker.getChild("spContainer"));
         if(this.asCardFace.id == 1)
         {
            this.setupAvatar(_setResPacker.getChild("spContainer"));
         }
         var _loc1_:BattleCardFaceCreator = new BattleCardFaceCreator(true);
         _loc1_.setView(_setResPacker.getChild("spContainer"),this.asCardFace.id);
         _setResPacker.setVisible("btnGet",!this._svc.hasObtained(this.asCardFace.id) && Boolean(this.asCardFace.isOnline) && Boolean(this.asCardFace.isShow));
         _setResPacker.setVisible("spOnline",(!this.asCardFace.isOnline || !this.asCardFace.isShow) && !this._svc.hasObtained(this.asCardFace.id));
         _setResPacker.setVisible("mcCheckbox",this._svc.hasObtained(this.asCardFace.id));
         _setResPacker.setFrame("mcCheckbox",this._svc.isCardFaceChosen(this.asCardFace.id) ? 1 : 2);
         _setResPacker.setButtonMode("mcCheckbox",true);
         _setResPacker.setMouseState("mcCheckbox",true);
         TipsManager.getInstance().addBattleCardFaceTips(_setResPacker.getChild("spContainer"),this.asCardFace.id);
      }
      
      private function setupAvatar(param1:*) : void
      {
         var _rideV2Svc:IRideServiceV2 = null;
         var _ridePetCardSvc:IRidePetCardService = null;
         var isLeft:Boolean = false;
         var com:* = param1;
         _rideV2Svc = ServiceContainer.getService(IRideService);
         _ridePetCardSvc = ServiceContainer.getService(IRidePetCardService);
         var clothesService:IClothesService = ServiceContainer.getService(IClothesService);
         isLeft = true;
         clothesService.getOthersAvatarInfo("",function(param1:AvatarInfo):void
         {
            var avatarService:IAvatarService = null;
            var avatar:Sprite = null;
            var scale:* = undefined;
            var sp:* = undefined;
            var avatarInfo:AvatarInfo = param1;
            if(avatarInfo.getClothes().length != 0)
            {
               avatarService = ServiceContainer.getService(IAvatarService);
               avatar = avatarService.getFullAvatar(100,100,avatarInfo,true,!isLeft,false,function():void
               {
                  var ridePetCard:* = undefined;
                  var domain:* = undefined;
                  var view:* = undefined;
                  var onGetView:Function = null;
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
               });
               scale = 0.7;
               sp = new Sprite();
               sp.name = "avatar";
               DisplayUtil.removeChildByName(sp,"avatar");
               sp.x = 64;
               sp.y = 160 - 10;
               sp.scaleX = scale;
               sp.scaleY = scale;
               sp.addChild(avatar);
               com.addChild(sp);
            }
         },UserInfo.nickName);
      }
   }
}

