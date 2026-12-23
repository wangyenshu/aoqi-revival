// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.commoncomponent
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.GlobalVariable;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.dialog.VipDialog;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.coolpet.ICoolPetService;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.vip.IVipService;
   
   public class PetBallNew implements IDispose
   {
      
      private static const DEFAULT_TEXT:String = "";
      
      public static const PetPackageMaxOpenGridNum:int = 84;
      
      private static const ArrayVipLvAddSize:Array = [0,6,6,6,3,3,3];
      
      private var _objIndex2VipLv_N:Object = null;
      
      private const Index2VipLv_N_old:Object = {
         12:"1",
         13:"1",
         14:"2",
         15:"2",
         16:"2",
         17:"3",
         18:"3",
         19:"3",
         20:"4",
         21:"4",
         22:"4",
         23:"5",
         24:"5",
         25:"5",
         26:"6",
         27:"6",
         28:"6",
         29:"6"
      };
      
      private const Index2VipLv_O:Object = {
         11:"1_experiencevip",
         12:"1_experiencevip",
         13:"2",
         14:"2",
         15:"3",
         16:"3",
         17:"4",
         18:"4",
         19:"5",
         20:"5",
         21:"6",
         22:"6",
         23:"6"
      };
      
      public const Index2VipLv:Object = this.Index2VipLv_N;
      
      private var _res:MovieClip;
      
      private var _info:PetBriefInfo;
      
      private var _index:int = 0;
      
      private var _page:int = 0;
      
      private var _pageItemNum:int = 12;
      
      private var _dictionary:IPetDictionaryDataService;
      
      private var _formation:IFormationService;
      
      private var _clickHandler:Function;
      
      private var _resProperty:Object = {};
      
      private var _isAddInfoTips:Boolean;
      
      private var _isRentPet:Boolean;
      
      private var _setResPacker:SetResPacker;
      
      public function PetBallNew(param1:MovieClip, param2:Boolean = false)
      {
         super();
         this._res = param1;
         this._setResPacker = new SetResPacker(param1);
         this._isAddInfoTips = param2;
         this.initService();
         this.initComponent();
         this.selected = false;
         new ClickHelper(this._res).regClickFunc("mcVip",this.onClickVip);
      }
      
      private function get Index2VipLv_N() : Object
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(this._objIndex2VipLv_N == null)
         {
            this._objIndex2VipLv_N = {};
            _loc1_ = PetPackageMaxOpenGridNum - 1;
            _loc3_ = ArrayVipLvAddSize.length - 1;
            while(_loc3_ >= 0)
            {
               _loc2_ = int(ArrayVipLvAddSize[_loc3_]);
               if(_loc2_ > 0)
               {
                  _loc4_ = 0;
                  while(_loc4_ < _loc2_)
                  {
                     this._objIndex2VipLv_N[_loc1_] = _loc3_ + "";
                     _loc1_--;
                     _loc4_++;
                  }
               }
               _loc3_--;
            }
         }
         return this._objIndex2VipLv_N;
      }
      
      private function onClickVip() : void
      {
         var _loc1_:String = this.Index2VipLv[this.indexR];
         var _loc2_:int = int(_loc1_.split("_")[0]);
         VipDialog.showMessageDialog("成为VIP" + _loc2_ + ", 马上拥有第" + (this.indexR + 1) + "个背包格子!",VipDialog.CHARGE_VIP);
      }
      
      public function setInfo(param1:PetBriefInfo, param2:Boolean = false) : void
      {
         this._res.mouseEnabled = true;
         this._info = param1;
         this._isRentPet = param2;
         if(this._spIconContainer != null)
         {
            DisplayUtil.clearFilters(this._spIconContainer);
         }
         if(param1 == null)
         {
            this.initComponent();
            this._res.buttonMode = false;
            this.updateBG();
            TipsManager.getInstance().removeTips(this._res);
            return;
         }
         if(!this.selected)
         {
            this._res.buttonMode = true;
         }
         if(this._info != null && this._info.summonerId > 0)
         {
            if(this._resProperty["info_summon"] != null)
            {
               this._res.gotoAndStop("info_summon");
            }
            else
            {
               this._res.gotoAndStop("info_normal");
            }
         }
         else
         {
            this._res.gotoAndStop("info_normal");
         }
         this.updateComponent();
      }
      
      private function updateComponent() : void
      {
         var _loc2_:Array = null;
         var _loc3_:IRideService = null;
         if(this._info == null)
         {
            if(Boolean(this._txtLevel))
            {
               this._txtLevel.text = DEFAULT_TEXT;
            }
            if(Boolean(this._txtName))
            {
               this._txtName.text = DEFAULT_TEXT;
            }
            if(Boolean(this._txtHp))
            {
               this._txtHp.text = DEFAULT_TEXT;
            }
            if(Boolean(this._battlePower))
            {
               this._battlePower.text = DEFAULT_TEXT;
            }
            if(Boolean(this._mcHealMovie))
            {
               this._mcHealMovie.gotoAndStop(1);
            }
            if(Boolean(this._mcHpBar))
            {
               this._mcHpBar.gotoAndStop(1);
            }
            this._spInFormation = this._res.getChildByName("inf") as Sprite;
            if(Boolean(this._spInFormation))
            {
               this._spInFormation.visible = false;
            }
            if(Boolean(this._res["mcRide"]))
            {
               this._res["mcRide"].visible = false;
            }
            if(Boolean(this._res["rent"]))
            {
               this._res["rent"].visible = false;
            }
            return;
         }
         if(Boolean(this._txtLevel))
         {
            this._txtLevel.text = this._info.level.toString();
         }
         if(Boolean(this._txtName))
         {
            this._setResPacker.setText("petname",this._info.nameAuto);
         }
         if(Boolean(this._txtHp))
         {
            this._setResPacker.setText(this._txtHp,this._info.curHp + "/" + this._info.maxHp);
         }
         if(Boolean(this._battlePower))
         {
            this._setResPacker.setText(this._battlePower,"战斗力：" + this._info.battlePower);
         }
         if(Boolean(this._mcHealMovie))
         {
            this._mcHealMovie.gotoAndStop(1);
         }
         var _loc1_:int = Math.round(Number(this._info.curHp) / this._info.maxHp * 100);
         if(_loc1_ == 0)
         {
            _loc1_ = 1;
         }
         else if(_loc1_ > 100)
         {
            _loc1_ = 100;
         }
         if(Boolean(this._mcHpBar))
         {
            this._mcHpBar.gotoAndStop(_loc1_);
         }
         if(this.info.curHp <= 0)
         {
            DisplayUtil.applyGray(this._spIconContainer);
         }
         this._spInFormation = this._res.getChildByName("inf") as Sprite;
         if(Boolean(this._spInFormation))
         {
            _loc2_ = this._formation.getCurrentFormationPet();
            this._spInFormation.visible = _loc2_.indexOf(this.info.id) != -1;
         }
         if(Boolean(this._res["mcRide"]))
         {
            _loc3_ = ServiceContainer.getService(IRideService) as IRideService;
            MovieClip(this._res["mcRide"]).visible = _loc3_.canRidePetIds().indexOf(this.info.raceId) != -1;
         }
         ServiceContainer.tryGetService(IPetIcon,this.onGetPetIcon,this,{"info":this.info});
         if(this._isAddInfoTips)
         {
            this.addPetInfoTips();
         }
         if(Boolean(this._res["rent"]))
         {
            this._res["rent"].visible = this._isRentPet;
         }
         this.updateBG();
      }
      
      private function updateBG() : void
      {
         var _loc1_:PetDictionaryDataItem = null;
         var _loc2_:ICoolPetService = null;
         if(Boolean(this._res["bg"]))
         {
            this._res["bg"].gotoAndStop(1);
            if(this._info != null)
            {
               _loc1_ = this._dictionary.getDataItemByRaceId(this._info.raceId);
               if(_loc1_.isSuperGodAttrPet())
               {
                  this._res["bg"].gotoAndStop(3);
               }
            }
         }
         if(this._res["spCool"] != null)
         {
            if(this._info != null)
            {
               _loc2_ = ServiceContainer.getService(ICoolPetService);
               this._res["spCool"].visible = _loc2_.getCoolPetRaceIds().indexOf(this.info.raceId) != -1;
            }
            else
            {
               this._res["spCool"].visible = false;
            }
         }
      }
      
      private function addPetInfoTips() : void
      {
         TipsManager.getInstance().removeTips(this._res);
         var _loc1_:String = "等级：<font color =\'#FF0000\'>" + this._info.level + "</font>";
         _loc1_ += "\n" + "天赋：<font color =\'#FF0000\'>" + this._info.giftDesc + "</font>";
         _loc1_ += "\n" + "战斗力：<font color =\'#FF0000\'>" + this._info.battlePower + "</font>";
         TipsManager.getInstance().addComplexTips(this._res,this._info.name,_loc1_);
      }
      
      public function showHealMovie() : void
      {
         this._mcHealMovie.addFrameScript(this._mcHealMovie.totalFrames - 1,this.onHealMovieEnd);
         this._mcHealMovie.gotoAndPlay(1);
      }
      
      private function onGetPetIcon(param1:IPetIcon, param2:Object) : void
      {
         var _loc3_:PetBriefInfo = param2.info;
         var _loc4_:PetIconContainer = param1.getPetIcon(_loc3_.faceId,PetIconType.FIGHT);
         if(this._spIconContainer.numChildren > 0)
         {
            this._spIconContainer.removeChildAt(0);
         }
         this._spIconContainer.addChild(_loc4_);
      }
      
      public function get selected() : Boolean
      {
         return this._res.currentFrame == 2 || this._res.currentFrame == 5;
      }
      
      public function set selected(param1:Boolean) : void
      {
         var _loc2_:String = this.Index2VipLv[this.indexR];
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         if(Boolean(_loc2_))
         {
            _loc3_ = int(_loc2_.split("_")[0]);
            _loc4_ = _loc2_.indexOf("experiencevip") != -1;
         }
         var _loc5_:Boolean = false;
         var _loc6_:IVipService = ServiceContainer.getService(IVipService);
         var _loc7_:Object = GlobalVariable.instance.getVar("newuservip171229");
         if(_loc4_ && Boolean(_loc6_.isExperienceVip()) && _loc7_ == null)
         {
            _loc5_ = true;
         }
         else if(_loc3_ <= _loc6_.myVipLevel)
         {
            _loc5_ = true;
         }
         this._res.mouseChildren = _loc3_ > 0 || _loc4_ && Boolean(_loc6_.isExperienceVip());
         if(param1)
         {
            if(this._info != null)
            {
               if(this._info.summonerId > 0)
               {
                  if(this._resProperty["info_summon_selected"] != null)
                  {
                     this._res.gotoAndStop("info_summon_selected");
                  }
                  else
                  {
                     this._res.gotoAndStop("info_selected");
                  }
               }
               else
               {
                  this._res.gotoAndStop("info_selected");
               }
               this._res.mouseEnabled = false;
            }
         }
         else
         {
            this._res.mouseEnabled = true;
            if(this._resProperty["locked_vip"] != null && !_loc5_ && this._info == null)
            {
               this._res.gotoAndStop("locked_vip");
               if(this._res.mcVip != null)
               {
                  this._res.mcVip.gotoAndStop(_loc3_);
                  this._res.mcVip.buttonMode = true;
                  this._res.mcVip.mouseChildren = false;
               }
            }
            else if(this._info != null && this._info.summonerId > 0)
            {
               if(this._resProperty["info_summon"] != null)
               {
                  this._res.gotoAndStop("info_summon");
               }
               else
               {
                  this._res.gotoAndStop("info_normal");
               }
            }
            else
            {
               this._res.gotoAndStop("info_normal");
            }
         }
         this.updateComponent();
      }
      
      public function get resSptire() : Sprite
      {
         return this._res;
      }
      
      public function get resSprite() : MovieClip
      {
         return this._res;
      }
      
      public function get info() : PetBriefInfo
      {
         return this._info;
      }
      
      private function initService() : void
      {
         this._dictionary = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         this._formation = ServiceContainer.getService(IFormationService) as IFormationService;
      }
      
      private function initComponent() : void
      {
         var _loc2_:String = null;
         var _loc1_:int = 1;
         while(_loc1_ <= this._res.totalFrames)
         {
            this._res.gotoAndStop(_loc1_);
            _loc2_ = this._res.currentFrameLabel;
            if(_loc2_ != null)
            {
               this._resProperty[_loc2_] = true;
            }
            _loc1_++;
         }
         this._res.gotoAndStop("info_selected");
         this._txtLevel = this._res.getChildByName("lv") as TextField;
         if(Boolean(this._txtLevel))
         {
            this._txtLevel.text = DEFAULT_TEXT;
         }
         this._txtName = this._res.getChildByName("petname") as TextField;
         if(Boolean(this._txtName))
         {
            this._txtName.text = DEFAULT_TEXT;
         }
         this._txtHp = this._res.getChildByName("hp") as TextField;
         if(Boolean(this._txtHp))
         {
            this._txtHp.text = DEFAULT_TEXT;
         }
         this._battlePower = this._res.getChildByName("battlep") as TextField;
         if(Boolean(this._battlePower))
         {
            this._battlePower.text = DEFAULT_TEXT;
         }
         this._spIconContainer = this._res.getChildByName("ic") as Sprite;
         if(Boolean(this._spIconContainer) && this._spIconContainer.hasOwnProperty("ic"))
         {
            this._spIconContainer = this._spIconContainer.getChildByName("ic") as Sprite;
         }
         if(Boolean(this._spIconContainer))
         {
            while(this._spIconContainer.numChildren > 0)
            {
               this._spIconContainer.removeChildAt(0);
            }
         }
         this._mcHpBar = this._res.getChildByName("hpbar") as MovieClip;
         if(Boolean(this._mcHpBar))
         {
            this._mcHpBar.gotoAndStop(1);
         }
         this._mcHealMovie = this._res.getChildByName("hm") as MovieClip;
         if(Boolean(this._mcHealMovie))
         {
            this._mcHealMovie.gotoAndStop(1);
         }
         this._spInFormation = this._res.getChildByName("inf") as Sprite;
         if(Boolean(this._spInFormation))
         {
            this._spInFormation.visible = false;
            TipsManager.getInstance().addTips(this._spInFormation,"该精灵在阵型中");
         }
         if(Boolean(this._res["rent"]))
         {
            this._res["rent"].visible = false;
         }
         if(Boolean(this._res["mcRide"]))
         {
            MovieClip(this._res["mcRide"]).visible = false;
         }
         this.selected = false;
      }
      
      private function onHealMovieEnd() : void
      {
         this._mcHealMovie.gotoAndStop(1);
      }
      
      public function addClickListener(param1:Function) : void
      {
         this._clickHandler = param1;
         this._res.addEventListener(MouseEvent.CLICK,this.onResClick);
      }
      
      public function removeClickListener() : void
      {
         this._clickHandler = null;
         this._res.removeEventListener(MouseEvent.CLICK,this.onResClick);
      }
      
      private function onResClick(param1:MouseEvent) : void
      {
         if(this._clickHandler != null && !this.selected)
         {
            this._clickHandler.apply(null,[this]);
         }
      }
      
      public function dispose() : void
      {
         this._clickHandler = null;
         this._res.removeEventListener(MouseEvent.CLICK,this.onResClick);
         this._res = null;
      }
      
      private function get indexR() : int
      {
         return this._page * this._pageItemNum + this._index;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function set index(param1:int) : void
      {
         this._index = param1;
      }
      
      public function get page() : int
      {
         return this._page;
      }
      
      public function set page(param1:int) : void
      {
         this._page = param1;
      }
      
      private function get _txtName() : TextField
      {
         return this.getChild("petname");
      }
      
      private function get _txtLevel() : TextField
      {
         return this.getChild("lv");
      }
      
      private function get _txtHp() : TextField
      {
         return this.getChild("hp");
      }
      
      private function get _mcHpBar() : MovieClip
      {
         return this.getChild("hpbar");
      }
      
      private function get _spIconContainer() : Sprite
      {
         var _loc1_:Sprite = this.getChild("ic");
         if(_loc1_ == null)
         {
            return null;
         }
         var _loc2_:Sprite = _loc1_.getChildByName("ic") as Sprite;
         if(_loc2_ != null)
         {
            return _loc2_;
         }
         return _loc1_;
      }
      
      private function get _mcHealMovie() : MovieClip
      {
         return this.getChild("hm");
      }
      
      private function get _spInFormation() : Sprite
      {
         return this.getChild("inf");
      }
      
      private function get _battlePower() : TextField
      {
         return this.getChild("battlep");
      }
      
      private function set _txtName(param1:TextField) : void
      {
      }
      
      private function set _txtLevel(param1:TextField) : void
      {
      }
      
      private function set _txtHp(param1:TextField) : void
      {
      }
      
      private function set _mcHpBar(param1:MovieClip) : void
      {
      }
      
      private function set _spIconContainer(param1:Sprite) : void
      {
      }
      
      private function set _mcHealMovie(param1:MovieClip) : void
      {
      }
      
      private function set _spInFormation(param1:Sprite) : void
      {
      }
      
      private function set _battlePower(param1:TextField) : void
      {
      }
      
      private function getChild(param1:String) : *
      {
         return this._setResPacker.getChild(param1);
      }
   }
}

