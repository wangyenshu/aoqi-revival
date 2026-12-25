// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.strategy
{
   import com.adobe.utils.StringUtil;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.TextEvent;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interacthelper.InteractHelperUtil;
   import mmo.interacthelper.heroskill.HeroSkillHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.entity.IBattle;
   import mmo.interfaces.battle.events.BattleEvent;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.buddy.IBuddyService;
   import mmo.interfaces.formation.FormationEvent;
   import mmo.interfaces.formation.FormationImageInfo;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.prettyimpress.IPrettyImpressService;
   import mmo.interfaces.superstar.ISuperStarService;
   import mmo.interfaces.usercard.IUserCardService;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.dialog.InteractUtil;
   
   public class StrategyPanel extends InteractDialogBase
   {
      
      private static const url_res:String = "interact/strategy_res";
      
      private static const cls_res:String = "mmo.interacthelper.strategy.MainPanel";
      
      private var _raceIds:Array;
      
      private var _petIcon:Sprite;
      
      private var _skillIcon:Sprite;
      
      private var _recInfo:Object;
      
      private var _container:Sprite;
      
      private var _petSendPlace:String;
      
      private var _btnGainPet:SimpleButton;
      
      private var _nickName:String;
      
      private var _userName:String;
      
      private var _curPetId:int = -1;
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var battleService:IBattleService = ServiceContainer.getService(IBattleService);
      
      private var formationService:IFormationService = ServiceContainer.getService(IFormationService);
      
      private var dictionaryService:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
      
      private var _isFormUser:Boolean;
      
      private var _showTOGetPet:Boolean;
      
      public function StrategyPanel(param1:Object, param2:Boolean = true, param3:Boolean = true)
      {
         super(url_res,cls_res,false);
         this._recInfo = param1;
         this._isFormUser = param2;
         this._showTOGetPet = param3;
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
         _res.gotoAndStop(this._isFormUser ? 1 : 2);
         this._petIcon = _res["petIcon"] as Sprite;
         this._container = _res["container"] as Sprite;
         this._skillIcon = _res["skillIcon"] as Sprite;
         this._btnGainPet = _res["btnGainPlace"] as SimpleButton;
         if(this._isFormUser)
         {
            this.initUserInfo();
         }
         this.initFormation();
         InteractUtil.setVisible(_res["btnPlayBattle"],this._recInfo.b != null);
         InteractUtil.setVisible(_res["btnGainPlace"],this._showTOGetPet);
      }
      
      private function initUserInfo() : void
      {
         var _loc1_:String = this._recInfo.n;
         var _loc2_:Array = _loc1_.split("|");
         this._userName = _loc2_[0];
         this._nickName = _loc2_[1];
         TextField(_res["nickname"]).htmlText = "<a href=\"event:" + this._nickName + "\">" + this._nickName + "</a>";
         TipsManager.getInstance().addComplexTips(_res["tips"],"","所有小奥奇的通关阵型均有机会被选为攻略阵型哦");
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         addEventListener(TextEvent.LINK,this.onUserCard);
         _clickHelper.regRegexFunc("pet[0-9]*",this.onClickPet);
         _clickHelper.regClickFunc("btnFriend",this.onAddFriend);
         _clickHelper.regClickFunc("btnFlower",this.onSendFlower);
         _clickHelper.regClickFunc("btnImpress",this.onSendImpress);
         _clickHelper.regClickFunc("btnGainPlace",this.onGainPlace);
         _clickHelper.regClickFunc("btnPlayBattle",this.onPlayBattle);
      }
      
      private function initFormation() : void
      {
         var _loc10_:int = 0;
         this._raceIds = [];
         var _loc1_:FormationImageInfo = FormationImageInfo.parseFormationInfo(this._recInfo.f,true);
         var _loc2_:int = int(_loc1_.formationId);
         var _loc3_:int = int(_loc1_.formationLevel);
         var _loc4_:String = _loc1_.positionStr;
         var _loc5_:Array = _loc1_.petArr;
         var _loc6_:Array = _loc4_.split("#");
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_.length)
         {
            _loc10_ = int(_loc6_[_loc7_]);
            this._raceIds[_loc7_] = -1;
            if(_loc10_ > 0)
            {
               this._raceIds[_loc7_] = this.getPetRaceId(_loc10_,_loc5_);
            }
            if(this._curPetId == -1 && _loc10_ > 0)
            {
               this._curPetId = _loc7_;
            }
            _loc7_++;
         }
         var _loc8_:Sprite = _res["spHeroSkill"];
         DisplayUtil.clearContainer(this._container);
         DisplayUtil.clearContainer(_loc8_);
         McDigitHelper.intToMCAuto(this.getZDL(),_res["spPower"]);
         var _loc9_:int = HeroSkillHelper.getDefaultHeroSkillId(_loc4_,_loc5_);
         this.interactHelper.addHeroSkillById(_loc8_,_loc9_);
         this.formationService.addEventListener(FormationEvent.DOWNLOAD_FORMATIONIMAGE_SUC,this.onLoadFormation);
         this.formationService.getOtherFormationImage(this._container,_loc2_,_loc3_,_loc4_,_loc5_,0,true);
      }
      
      private function getZDL() : int
      {
         var _loc1_:int = 0;
         if(this._isFormUser)
         {
            _loc1_ = int(this._recInfo.f.zdl);
         }
         else
         {
            _loc1_ = int(this._recInfo.f.rzd);
         }
         return _loc1_;
      }
      
      private function getPetRaceId(param1:int, param2:Array) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1 == param2[_loc3_].id)
            {
               return param2[_loc3_].r;
            }
            _loc3_++;
         }
         return -1;
      }
      
      private function onLoadFormation(param1:FormationEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Sprite = this._container.getChildAt(0) as Sprite;
         var _loc4_:int = 0;
         while(_loc4_ < this._raceIds.length)
         {
            if(this._raceIds[_loc4_] > 0)
            {
               _loc2_ = _loc3_.getChildByName("pet" + _loc4_) as MovieClip;
               _loc2_.buttonMode = true;
               _loc2_.mouseChildren = false;
            }
            _loc4_++;
         }
         var _loc5_:int = this._curPetId;
         this._curPetId = -1;
         this.onClickPet("pet" + _loc5_);
         this.formationService.removeEventListener(FormationEvent.DOWNLOAD_FORMATIONIMAGE_SUC,this.onLoadFormation);
      }
      
      private function onAddFriend() : void
      {
         if(this._userName == UserInfo.userName)
         {
            NewDialog.showMessage("不能添加自己好友哦！");
            return;
         }
         var _loc1_:IBuddyService = ServiceContainer.getService(IBuddyService);
         _loc1_.sendAddBuddyRequest(this._userName);
      }
      
      private function onSendFlower() : void
      {
         if(this._userName == UserInfo.userName)
         {
            NewDialog.showMessage("不能给自己送花哦！");
            return;
         }
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(ISuperStarService,function(param1:ISuperStarService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showFlowerWorkShop(_userName);
         });
      }
      
      private function onSendImpress() : void
      {
         if(this._nickName == UserInfo.nickName)
         {
            NewDialog.showMessage("不能给自己送印象哦！");
            return;
         }
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IPrettyImpressService,function(param1:IPrettyImpressService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.openSetImpressPanel(_nickName);
         });
      }
      
      private function onUserCard(param1:TextEvent) : void
      {
         var evt:TextEvent = param1;
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IUserCardService,function(param1:IUserCardService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showUserCardByNickname(_nickName);
         });
      }
      
      private function onPlayBattle() : void
      {
         var battle:IBattle = null;
         var onBattleDispose:Function = null;
         onBattleDispose = function(param1:BattleEvent):void
         {
            show();
            battle.removeEventListener(BattleEvent.ON_BATTLE_DISPOSE,onBattleDispose);
         };
         battle = this.battleService.playBattleResult(this._recInfo.b);
         battle.addEventListener(BattleEvent.ON_BATTLE_DISPOSE,onBattleDispose);
      }
      
      private function onGainPlace() : void
      {
         if(StringUtil.isNullOrEmpty(this._petSendPlace))
         {
            return;
         }
         var _loc1_:IPetCollection = ServiceContainer.getService(IPetCollection);
         _loc1_.goToGetPet(this._raceIds[this._curPetId]);
      }
      
      private function onClickPet(param1:String) : void
      {
         var _loc2_:int = int(param1.substr(3));
         if(this._curPetId == _loc2_)
         {
            return;
         }
         this._curPetId = _loc2_;
         this.selectPet(this._raceIds[_loc2_]);
         var _loc3_:Sprite = this._container.getChildAt(0) as Sprite;
         var _loc4_:MovieClip = _loc3_.getChildByName("pet" + _loc2_) as MovieClip;
      }
      
      private function selectPet(param1:int) : void
      {
         DisplayUtil.clearContainer(this._petIcon);
         DisplayUtil.clearContainer(this._skillIcon);
         this.interactHelper.addNewSkillIcon(this._skillIcon,param1);
         this._petIcon.addChild(new PetIconContainer(param1,PetIconType.LARGE,0,0));
         var _loc2_:PetDictionaryDataItem = this.dictionaryService.getDataItemByRaceId(param1);
         _res["petname"].text = _loc2_.orgName;
         this._petSendPlace = _loc2_.sendPlace;
         if(StringUtil.isNullOrEmpty(_loc2_.sendPlace))
         {
            InteractHelperUtil.applyGrayWithTips(this._btnGainPet,"已绝版");
         }
         else
         {
            InteractHelperUtil.clearFiltersWithTips(this._btnGainPet,"");
         }
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         removeEventListener(TextEvent.LINK,this.onUserCard);
      }
   }
}

