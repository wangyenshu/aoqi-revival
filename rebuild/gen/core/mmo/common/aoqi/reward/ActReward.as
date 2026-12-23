// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.DisplayUtil;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.aoqi.reward.fragment.ActRewardFragmentCollection;
   import mmo.common.aoqi.reward.fragment.IActRewardFragment;
   import mmo.common.aoqi.reward.helper.ActRewardMaterialHelper;
   import mmo.common.aoqi.reward.pet.ActPetPool;
   import mmo.common.aoqi.reward.pet.ActPetPrize;
   import mmo.common.aoqi.reward.process.ActRewardProcessBase;
   import mmo.common.aoqi.reward.process.ActRewardProcessCombo;
   import mmo.common.aoqi.reward.process.ActRewardProcessCompensate;
   import mmo.common.aoqi.reward.process.ActRewardProcessFusion;
   import mmo.common.aoqi.reward.process.ActRewardProcessPet;
   import mmo.common.aoqi.reward.process.ActRewardProcessStrengthen;
   import mmo.common.aoqi.reward.type.ActRewardPetType;
   import mmo.common.aoqi.reward.type.ActRewardType;
   import mmo.common.helper.ActUtil;
   import mmo.common.unifiedicon.UnifiedIcon;
   import mmo.common.unifiedicon.UnifiedIconParams;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.strengthencombo.StrengthenComboItem;
   import mmo.interfaces.title.ITitleService;
   import mmo.interfaces.title.TitleItem;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   
   public class ActReward
   {
      
      protected var _rewardType:ActRewardType;
      
      protected var _rewardProcess:ActRewardProcessBase;
      
      protected var _rewardTypeString:String = "";
      
      protected var _rewardParamsString:String = "";
      
      protected var _index:int;
      
      protected var _serverIndex:int;
      
      protected var _basicDescription:String;
      
      protected const DESCRIPTION_DELIM:String = "#";
      
      protected const FUSION_OR_DELIM:String = "|";
      
      protected const COMBO_AND_DELIM:String = "#";
      
      protected const TYPE_DELIM:String = ":";
      
      protected const SC_COM_DELIM:String = "?";
      
      protected var _hasClaimed:Boolean;
      
      protected var _fragmentCollection:ActRewardFragmentCollection;
      
      protected var _scItem:StrengthenComboItem;
      
      protected var _filter:*;
      
      protected var _petPrize:ActPetPrize;
      
      protected var _possessedRewards:Array = [];
      
      protected var _basicParams:String = "";
      
      protected var _isCompensation:Boolean = false;
      
      protected var _finishSkinEffectCallBack:Function = null;
      
      public function ActReward(param1:int = 0, param2:int = 0, param3:String = "")
      {
         super();
         this._rewardType = ActRewardType.BASIC;
         this._index = param1;
         this._serverIndex = param2;
         this._basicDescription = param3;
         this._fragmentCollection = new ActRewardFragmentCollection();
      }
      
      public function setFinishSkinEffectCallBack(param1:Function) : void
      {
         this._finishSkinEffectCallBack = param1;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get serverIndex() : int
      {
         return this._serverIndex;
      }
      
      public function get possessedRewards() : Array
      {
         return this._possessedRewards;
      }
      
      public function get primeR() : ActReward
      {
         if(this.isTypeCompensate)
         {
            return this._possessedRewards[0];
         }
         return null;
      }
      
      public function get compensateR() : ActReward
      {
         if(this.isTypeCompensate)
         {
            return this._possessedRewards[1];
         }
         return null;
      }
      
      public function get rewardParams() : String
      {
         return this._rewardParamsString;
      }
      
      public function get rewardParamsAsInt() : int
      {
         return parseInt(this._rewardParamsString);
      }
      
      protected function newOne(param1:int = 0, param2:int = 0, param3:String = "") : ActReward
      {
         return new ActReward(param1,param2,param3);
      }
      
      public function initConfig(param1:Object) : ActReward
      {
         var key:String = null;
         var value:* = undefined;
         var config:Object = param1;
         var trimKey:Function = function(param1:String):String
         {
            return StringUtil.trim(param1);
         };
         this._rewardTypeString = "";
         this._rewardParamsString = "";
         for(key in config)
         {
            value = config[key];
            key = trimKey(key);
            switch(key)
            {
               case "index":
                  this._index = parseInt(value);
                  break;
               case "serverIndex":
                  this._serverIndex = parseInt(value);
                  break;
               case "basicDescription":
                  this._basicDescription = value;
                  break;
               case "rewardType":
                  this._rewardTypeString = value;
                  break;
               case "rewardParams":
                  this._rewardParamsString = value;
                  break;
               default:
                  this._fragmentCollection.tryAddAny(key,value);
            }
         }
         if(this._rewardParamsString != "")
         {
            this.handleParams(config);
         }
         return this;
      }
      
      public function initData(param1:Object) : ActReward
      {
         this.initDataInFragments(param1);
         return this;
      }
      
      protected function initDataInFragments(param1:Object) : void
      {
         var params:Object = param1;
         this._fragmentCollection.forEach(function(param1:String, param2:IActRewardFragment):void
         {
            if(StringUtil.isNullOrEmpty(param2.serverKey))
            {
               return;
            }
            if(params.hasOwnProperty(biStr) && Boolean(params[biStr].hasOwnProperty(formatKey(param2.serverKey))))
            {
               param2.setData(params[biStr][formatKey(param2.serverKey)]);
            }
         });
      }
      
      internal function initDataByBiKey(param1:Object, param2:String) : ActReward
      {
         if(!StringUtil.isNullOrEmpty(param2))
         {
            this._hasClaimed = param1.hasOwnProperty(this.biStr) ? Boolean(param1[this.biStr][this.formatKey(param2)]) : false;
         }
         return this.initData(param1);
      }
      
      private function handleParams(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         if(this._rewardParamsString.indexOf(this.SC_COM_DELIM) != -1)
         {
            this.setAtom(this._rewardParamsString,this._rewardTypeString,param1);
            return;
         }
         if(this._rewardParamsString.indexOf(this.FUSION_OR_DELIM) != -1)
         {
            this._rewardType = ActRewardType.FUSION_OR;
            _loc2_ = this._rewardParamsString.split(this.FUSION_OR_DELIM);
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               this._possessedRewards.push(this.newOne(_loc3_,_loc3_).initConfig({"rewardParams":_loc2_[_loc3_]}));
               _loc3_++;
            }
         }
         else if(this._rewardParamsString.indexOf(this.COMBO_AND_DELIM) != -1)
         {
            this._rewardType = ActRewardType.COMBO_AND;
            _loc4_ = this._rewardParamsString.split(this.COMBO_AND_DELIM);
            _loc5_ = 0;
            while(_loc5_ < _loc4_.length)
            {
               this._possessedRewards.push(this.newOne(_loc5_,this._serverIndex).initConfig({"rewardParams":_loc4_[_loc5_]}));
               _loc5_++;
            }
         }
         else
         {
            this.setAtom(this._rewardParamsString,this._rewardTypeString,param1);
         }
      }
      
      protected function setAtom(param1:String, param2:String = "", param3:Object = null) : void
      {
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:int = 0;
         if(StringUtil.isNullOrEmpty(param1))
         {
            return;
         }
         var _loc4_:int = param1.indexOf(this.TYPE_DELIM);
         if(!StringUtil.isNullOrEmpty(param2) || _loc4_ != -1)
         {
            if(StringUtil.isNullOrEmpty(param2))
            {
               _loc5_ = param1.substr(0,_loc4_);
               _loc6_ = param1.substr(_loc4_ + 1);
            }
            else
            {
               _loc5_ = param2;
               _loc6_ = param1;
            }
            if(ActRewardType.BASIC.hasMatch(_loc5_))
            {
               this.setRelatedBasic(_loc6_);
            }
            else if(ActRewardType.ITEM.hasMatch(_loc5_))
            {
               this.setRelatedItem(_loc6_);
            }
            else if(ActRewardType.STRENGTHEN.hasMatch(_loc5_))
            {
               _loc7_ = _loc6_.split(this.SC_COM_DELIM)[0];
               _loc8_ = _loc6_.split(this.SC_COM_DELIM).length > 1 ? _loc6_.split(this.SC_COM_DELIM)[1] : "";
               this.setRelatedStrengthen(StrengthenComboItem.createByString(_loc7_,_loc8_).autoFillDisplayType(),param3["filter"]);
            }
            else if(ActRewardType.PET.hasMatch(_loc5_))
            {
               _loc9_ = parseInt(_loc6_);
               if(ActRewardPetType.GAIN.hasMatch(_loc5_) || ActRewardPetType.SKIN.hasMatch(_loc5_))
               {
                  this.setRelatedPet(_loc9_,ActPetPrize.PET_GAIN);
               }
               else if(ActRewardPetType.OPEN.hasMatch(_loc5_))
               {
                  this.setRelatedPet(_loc9_,ActPetPrize.PET_OPEN);
               }
               else if(ActRewardPetType.ITEM.hasMatch(_loc5_))
               {
                  this.setRelatedPet(_loc9_,ActPetPrize.PET_AS_ITEM);
               }
            }
            else if(ActRewardType.TITLE.hasMatch(_loc5_))
            {
               this.setRelatedTitle(_loc6_);
            }
            else if(this.matchOthers(_loc5_))
            {
               this.setOther(_loc5_,_loc6_);
            }
            else
            {
               this.setRelatedItem(param1);
            }
         }
         else
         {
            this.setOther(param1);
         }
      }
      
      protected function matchOthers(param1:String) : Boolean
      {
         return ActRewardType.isOthers(param1);
      }
      
      public function setRelatedBasic(param1:String) : ActReward
      {
         this._rewardType = ActRewardType.BASIC;
         this._basicParams = param1;
         return this;
      }
      
      public function setRelatedItem(param1:String) : ActReward
      {
         var _loc2_:int = 0;
         if(param1.match(/^100:/) != null)
         {
            _loc2_ = parseInt(param1.split(":")[1]);
            this.setRelatedPet(_loc2_,ActPetPrize.PET_AS_ITEM);
            return this;
         }
         this._rewardType = ActRewardType.ITEM;
         this._rewardParamsString = param1;
         return this;
      }
      
      public function setRelatedStrengthen(param1:StrengthenComboItem, param2:*) : ActReward
      {
         this._rewardType = ActRewardType.STRENGTHEN;
         this._scItem = param1;
         this._filter = param2;
         return this;
      }
      
      public function setRelatedPet(param1:int, param2:int) : ActReward
      {
         this._rewardType = ActRewardType.PET;
         this._petPrize = new ActPetPrize(param1,param2);
         return this;
      }
      
      public function setRelatedRewards(param1:Array) : ActReward
      {
         this._rewardType = ActRewardType.FUSION_OR;
         this._possessedRewards = param1;
         return this;
      }
      
      public function setRelatedTitle(param1:String) : ActReward
      {
         this._rewardType = ActRewardType.TITLE;
         this._rewardParamsString = param1;
         return this;
      }
      
      public function setOther(param1:String, param2:String = "") : ActReward
      {
         this._rewardType = ActRewardType.BASIC;
         this._rewardTypeString = param1;
         this._rewardParamsString = param2;
         return this;
      }
      
      protected function initProcess(param1:int = 0) : void
      {
         switch(this._rewardType)
         {
            case ActRewardType.STRENGTHEN:
               this._rewardProcess = new ActRewardProcessStrengthen(this,this._scItem,this._filter);
               break;
            case ActRewardType.PET:
               this._rewardProcess = new ActRewardProcessPet(this,this.getPetPrize());
               break;
            case ActRewardType.FUSION_OR:
               this._rewardProcess = new ActRewardProcessFusion(this,param1);
               break;
            case ActRewardType.COMBO_AND:
               this._rewardProcess = new ActRewardProcessCombo(this);
               break;
            case ActRewardType.COMPENSATE:
               this._rewardProcess = new ActRewardProcessCompensate(this,this.hasLastLeft());
               break;
            default:
               this._rewardProcess = new ActRewardProcessBase(this);
         }
         this.setProcessParams();
      }
      
      protected function setProcessParams() : void
      {
         this._rewardProcess.setExtParams({});
      }
      
      public function claimReward(param1:Function, param2:Function = null, param3:int = -1) : void
      {
         var func:Function = param1;
         var callbackAfterUpdated:Function = param2;
         var selection:int = param3;
         this.setSelection(selection,function(param1:int):void
         {
            var finalSelect:int = param1;
            initProcess(finalSelect);
            _rewardProcess.claimReward(func,function():void
            {
               succeedClaim();
               afterClaimed(callbackAfterUpdated);
            });
         });
      }
      
      protected function setSelection(param1:int, param2:Function) : void
      {
         if(param1 < 0)
         {
            if(this._rewardType == ActRewardType.FUSION_OR && this.hasLastLeft())
            {
               param1 = this._possessedRewards.length - 1;
            }
            else
            {
               param1 = 0;
            }
         }
         if(param1 < 0)
         {
            throw new Error("ActReward has not be selected");
         }
         InteractUtil.applyCallback(param2,[param1]);
      }
      
      protected function hasLastLeft() : Boolean
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._possessedRewards.length - 1)
         {
            if(!this._possessedRewards[_loc1_].hasAcquired())
            {
               return false;
            }
            _loc1_++;
         }
         return true;
      }
      
      public function confirmClaim(param1:Function) : void
      {
         InteractUtil.applyCallback(param1);
      }
      
      public function afterClaimed(param1:Function) : void
      {
         InteractUtil.applyCallback(param1);
      }
      
      public function succeedClaim() : void
      {
         var mainR:ActReward = null;
         if(this._rewardType == ActRewardType.PET)
         {
            if(!this._petPrize.isOpen)
            {
               this._petPrize.markTurnState();
            }
         }
         if(this.isTypeCombo)
         {
            this._possessedRewards.forEach(function(param1:ActReward, ... rest):void
            {
               param1.succeedClaim();
            });
         }
         if(this.isTypeCompensate)
         {
            mainR = this._possessedRewards[0];
            if(!mainR.hasAcquired())
            {
               this._possessedRewards[0].succeedClaim();
            }
            else
            {
               this._possessedRewards[1].succeedClaim();
            }
         }
         this._hasClaimed = true;
         this._fragmentCollection.afterRewardClaimed();
      }
      
      public function setClaimedState(param1:Boolean) : void
      {
         this._hasClaimed = param1;
      }
      
      public function get accessible() : Boolean
      {
         return true;
      }
      
      public function get hasClaimed() : Boolean
      {
         return this._hasClaimed;
      }
      
      public function get disabledTips() : String
      {
         return "";
      }
      
      public function get basicDescription() : String
      {
         if(this._basicDescription == "")
         {
            return this.getStandardName(true);
         }
         return this._basicDescription;
      }
      
      public function getStandardName(param1:Boolean = true) : String
      {
         var titleSvc:ITitleService = null;
         var withPostfix:Boolean = param1;
         if(this._rewardType == ActRewardType.ITEM)
         {
            return ActRewardMaterialHelper.getFullDesc(this._rewardParamsString,withPostfix);
         }
         if(this._rewardType == ActRewardType.STRENGTHEN)
         {
            return "指定强化";
         }
         if(this._rewardType == ActRewardType.PET)
         {
            return this.getPetPrize().name;
         }
         if(this._rewardType == ActRewardType.TITLE)
         {
            titleSvc = forSvc(ITitleService);
            return "称号[" + titleSvc.getTitleItemById(this.rewardParamsAsInt).titleName + "]";
         }
         if(this._rewardType == ActRewardType.COMBO_AND && this.isAssembledByItem)
         {
            return ActRewardMaterialHelper.combiningTerms(this._possessedRewards.map(function(param1:ActReward, ... rest):String
            {
               return param1.getStandardName(true);
            })).join(",");
         }
         return "";
      }
      
      public function updatePetPrize(param1:ActPetPool) : void
      {
         var petPool:ActPetPool = param1;
         if(this._possessedRewards != null && this._possessedRewards.length > 0)
         {
            this._possessedRewards.forEach(function(param1:ActReward, ... rest):*
            {
               param1.updatePetPrize(petPool);
            });
         }
         if(Boolean(this._petPrize) && !this._petPrize.isItem)
         {
            petPool.pushPet(this._petPrize);
         }
      }
      
      public function getPetPrize() : ActPetPrize
      {
         return this._petPrize;
      }
      
      public function addTips(param1:*) : void
      {
         var ds:Array = null;
         var clothIds:Array = null;
         var target:* = param1;
         TipsManager.getInstance().removeTips(target);
         if(this._rewardType == ActRewardType.ITEM)
         {
            TipsHelper.addTips_MaterialCommonData(target,MaterialCommonData.create(this._rewardParamsString));
         }
         else if(this._rewardType == ActRewardType.PET)
         {
            this.getPetPrize().addViewTips(target);
         }
         else if(this._basicDescription.indexOf(this.DESCRIPTION_DELIM) != -1)
         {
            ds = this._basicDescription.split(this.DESCRIPTION_DELIM);
            TipsManager.getInstance().addComplexTips(target,ds[0],ds[1]);
         }
         else
         {
            if(this._rewardType == ActRewardType.COMBO_AND)
            {
               if(this._possessedRewards.every(function(param1:ActReward, ... rest):Boolean
               {
                  return param1.isCloth();
               }))
               {
                  clothIds = this._possessedRewards.map(function(param1:ActReward, ... rest):int
                  {
                     return MaterialCommonData.create(param1.rewardParams).id;
                  });
                  TipsManager.getInstance().addClothesTips(target,clothIds.join(";"));
                  return;
               }
            }
            TipsManager.getInstance().addTips(target,this.basicDescription);
         }
      }
      
      private function isCloth() : Boolean
      {
         var _loc1_:MaterialCommonData = null;
         if(this.isTypeItem)
         {
            _loc1_ = MaterialCommonData.create(this._rewardParamsString);
            return _loc1_.type == MaterialTypes.CLOTHES;
         }
         return false;
      }
      
      public function hasAcquired() : Boolean
      {
         var acquireAll:Boolean = false;
         var mat:MaterialCommonData = null;
         var clothesSvc:IClothesService = null;
         var titleSvc:ITitleService = null;
         acquireAll = false;
         if(this._rewardType == ActRewardType.PET)
         {
            acquireAll = this.getPetPrize().isOpen;
         }
         if(this._rewardType == ActRewardType.ITEM)
         {
            mat = MaterialCommonData.create(this._rewardParamsString);
            if(mat.type == MaterialTypes.CLOTHES)
            {
               clothesSvc = forSvc(IClothesService);
               acquireAll = Boolean(clothesSvc.hasMaterial(mat.id)) && clothesSvc.getMyMaterialById(mat.id).quantity > 0;
            }
         }
         if(this._rewardType == ActRewardType.TITLE)
         {
            titleSvc = forSvc(ITitleService);
            acquireAll = Boolean(titleSvc.hasGotTitle(this.rewardParamsAsInt));
         }
         if(this._rewardType == ActRewardType.COMBO_AND)
         {
            acquireAll = true;
            this._possessedRewards.forEach(function(param1:ActReward, ... rest):void
            {
               acquireAll = acquireAll && param1.hasAcquired();
            });
         }
         return acquireAll;
      }
      
      public function addMaterialContent(param1:*, param2:Number = 60) : void
      {
         if(this.isTypeCompensate)
         {
            this._possessedRewards[0].addMaterialContent(param1,param2);
            return;
         }
         TipsManager.getInstance().removeTips(param1);
         DisplayUtil.clearContainer(param1);
         if(param1 is GComponent)
         {
            this.addMaterialContentG(param1,param2);
         }
         else
         {
            this.addMaterialContentSp(param1,param2);
         }
      }
      
      protected function addMaterialContentSp(param1:*, param2:Number = 60) : void
      {
         var _loc3_:Sprite = null;
         var _loc4_:SimpleButton = null;
         param1.addChild(this.getCornerIconSp(param1,param2));
         if(this.clickRequire)
         {
            _loc3_ = new Sprite();
            _loc3_.graphics.beginFill(0,0.01);
            _loc3_.graphics.drawRect(0,0,param2,param2);
            _loc3_.graphics.endFill();
            _loc4_ = new SimpleButton(null,null,null,_loc3_);
            _loc4_.addEventListener(MouseEvent.CLICK,this.onClickContent);
            this.addTips(_loc4_);
            param1.addChild(_loc4_);
         }
      }
      
      protected function addMaterialContentG(param1:*, param2:Number = 60) : void
      {
         var _loc6_:Sprite = null;
         var _loc7_:GButton = null;
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         if(param2 == 0 && param1 is GComponent)
         {
            param2 = Math.min(param1.width,param1.height);
            _loc3_ = (param1.width - param2) / 2;
            _loc4_ = (param1.height - param2) / 2;
         }
         var _loc5_:GComponent = this.getLeftUpIconGCom(param1,param2);
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         param1.addChild(_loc5_);
         if(this.clickRequire)
         {
            _loc6_ = new Sprite();
            _loc6_.graphics.beginFill(0,1);
            _loc6_.graphics.drawRect(_loc3_,_loc4_,param2,param2);
            _loc6_.graphics.endFill();
            _loc7_ = new GButton(_loc6_);
            _loc7_.addEventListener(MouseEvent.CLICK,this.onClickContent);
            _loc7_.opaque = true;
            this.addTips(_loc7_);
            param1.addChild(_loc7_);
         }
      }
      
      protected function getCornerIconSp(param1:*, param2:Number) : Sprite
      {
         var scIconCon:Sprite = null;
         var uIcon:UnifiedIcon = null;
         var titleSvc:ITitleService = null;
         var titleView:Sprite = null;
         var titleItem:TitleItem = null;
         var tipsContainer:* = param1;
         var size:Number = param2;
         var iconParamsObj:Object = this.fixUnifiedIconParamsObj({});
         if(this._rewardType == ActRewardType.ITEM)
         {
            iconParamsObj["info"] = this.fixMaterialUnifiedInfo();
         }
         else
         {
            if(this._rewardType == ActRewardType.STRENGTHEN)
            {
               scIconCon = new Sprite();
               forSvc(IStrengthenComboService,function(param1:IStrengthenComboService):*
               {
                  var _loc4_:Array = null;
                  var _loc5_:int = 0;
                  var _loc2_:int = -1;
                  if(filter is Array && filter.length == 1)
                  {
                     _loc2_ = int(filter[0]);
                  }
                  else if(filter is Number)
                  {
                     _loc2_ = Math.floor(filter);
                  }
                  else if(filter is String)
                  {
                     _loc4_ = ActUtil.strToIntArray(filter as String);
                     _loc5_ = _loc4_.length - 1;
                     while(_loc5_ >= 0)
                     {
                        if(_loc4_[_loc5_] <= 0)
                        {
                           _loc4_.splice(_loc5_,1);
                        }
                        _loc5_--;
                     }
                     if(_loc4_.length == 1)
                     {
                        _loc2_ = int(_loc4_[0]);
                     }
                  }
                  var _loc3_:Sprite = param1.getStrengthenItemIcon(_scItem,_loc2_);
                  _loc3_.scaleX = _loc3_.scaleY = size / 60;
                  _loc3_.x = _loc3_.y = size / 2;
                  scIconCon.addChild(_loc3_);
               });
               return scIconCon;
            }
            if(this._rewardType == ActRewardType.PET)
            {
               iconParamsObj["info"] = "100:" + this.getPetPrize().raceId;
            }
            else if(this._rewardType == ActRewardType.COMBO_AND && this.isAssembledCloth)
            {
               return this.getAvatarIcon(tipsContainer,size);
            }
         }
         if(this._rewardType == ActRewardType.COMBO_AND && this.isAssembledByItem)
         {
            iconParamsObj["info"] = this.assembledMaterial;
         }
         if(iconParamsObj.hasOwnProperty("info"))
         {
            uIcon = new UnifiedIcon(UnifiedIconParams.createFromObj(iconParamsObj));
            return this.fixUnifiedIcon(uIcon,size);
         }
         if(this._rewardType == ActRewardType.TITLE)
         {
            titleSvc = forSvc(ITitleService);
            titleView = titleSvc.getTitleSpriteById(this.rewardParamsAsInt);
            titleView.scaleX = titleView.scaleY = size / 120;
            titleView.x = titleView.y = size / 2;
            titleItem = titleSvc.getTitleItemById(this.rewardParamsAsInt);
            TipsManager.getInstance().addComplexTips(titleView,titleItem.titleName,titleItem.titleDesc);
            return titleView;
         }
         return new Sprite();
      }
      
      protected function fixUnifiedIconParamsObj(param1:Object) : Object
      {
         param1["tips"] = true;
         param1["withNum"] = !this.isCloth();
         return param1;
      }
      
      private function fixMaterialUnifiedInfo() : String
      {
         return this._rewardParamsString;
      }
      
      protected function fixUnifiedIcon(param1:UnifiedIcon, param2:Number) : UnifiedIcon
      {
         return param1.setSize(param2);
      }
      
      protected function get assembledMaterial() : String
      {
         var counter:HashMap = null;
         var materials:Array = null;
         counter = new HashMap();
         this._possessedRewards.forEach(function(param1:ActReward, ... rest):void
         {
            var _loc3_:String = param1._rewardParamsString;
            counter.add(_loc3_,(counter.containsKey(_loc3_) ? counter.getValue(_loc3_) : 0) + 1);
         });
         materials = [];
         counter.each2(function(param1:String, param2:int):void
         {
            materials.push(param1 + (param2 > 1 ? ":" + param2 : ""));
         });
         return materials.join("#");
      }
      
      protected function getLeftUpIconGCom(param1:*, param2:Number) : GComponent
      {
         return new GComponent(this.getCornerIconSp(param1,param2));
      }
      
      public function get isAssembledByItem() : Boolean
      {
         if(this._rewardType == ActRewardType.ITEM)
         {
            return true;
         }
         if(this._rewardType == ActRewardType.COMBO_AND || this._rewardType == ActRewardType.FUSION_OR)
         {
            return !this._possessedRewards.some(function(param1:ActReward, ... rest):Boolean
            {
               return !param1.isAssembledByItem;
            });
         }
         return false;
      }
      
      protected function get isAssembledCloth() : Boolean
      {
         if(this._rewardType == ActRewardType.COMBO_AND)
         {
            return !this._possessedRewards.some(function(param1:ActReward, ... rest):Boolean
            {
               return !(param1.isTypeItem && MaterialCommonData.create(param1.rewardParams).type == MaterialTypes.CLOTHES);
            });
         }
         return false;
      }
      
      protected function get clickRequire() : Boolean
      {
         if(this._rewardType == ActRewardType.PET)
         {
            return true;
         }
         return false;
      }
      
      protected function onClickContent(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         if(this._rewardType == ActRewardType.PET)
         {
            this.getPetPrize().showInfoOrEffect(function():*
            {
               finishSkinEffectCallBack();
            });
         }
      }
      
      protected function finishSkinEffectCallBack() : void
      {
         if(this._finishSkinEffectCallBack != null)
         {
            this._finishSkinEffectCallBack();
         }
      }
      
      public function getMaterialContentQuantity(param1:Boolean = true) : String
      {
         if(this.isTypeItem)
         {
            return ActRewardMaterialHelper.getPostfix(this._rewardParamsString,param1);
         }
         return "";
      }
      
      public function get additionalDesc() : String
      {
         if(this.isTypePet && !this.getPetPrize().isItem && this.getPetPrize().getRequirePetName() != "")
         {
            return "需放入" + this.getPetPrize().getRequirePetName();
         }
         return "";
      }
      
      public function setRewardBox(param1:*, param2:Number = 60) : void
      {
         var _loc3_:ISetResPacker = param1 is GComponent ? new SetGResPacker(param1) : new SetResPacker(param1);
         _loc3_.setText("txtName",this.basicDescription);
         _loc3_.setVisible("spClaimed",this.hasClaimed);
         if(this._rewardType == ActRewardType.PET)
         {
            _loc3_.setVisible("spGain",this.getPetPrize().isGain);
            _loc3_.setVisible("btnEvol",this.getPetPrize().justOpen);
         }
         else
         {
            _loc3_.setVisible("spGain",this.hasAcquired());
            _loc3_.setVisible("btnEvol",false);
         }
         if(Boolean(_loc3_.getChild("spContainerBase")))
         {
            param2 = Math.min(_loc3_.getChild("spContainerBase").width,_loc3_.getChild("spContainerBase").height);
            _loc3_.setVisible("spContainerBase");
         }
         if(Boolean(_loc3_.getChild("spContainer")))
         {
            this.addMaterialContent(_loc3_.getChild("spContainer"),param2);
         }
         _loc3_.setText("txtNum",this.getMaterialContentQuantity());
         _loc3_.setMouseState("txtNum");
         _loc3_.setText("txtAdditional",this.additionalDesc);
         _loc3_.setMouseState("txtAdditional");
         if(this.isTypeCompensate)
         {
            if(Boolean(_loc3_.getChild("btnCompensate")))
            {
               TipsManager.getInstance().addComplexTips(_loc3_.getChild("btnCompensate"),"补偿奖励",this.compensateR.getStandardName());
            }
         }
      }
      
      public function getAvatarIcon(param1:*, param2:Number) : Sprite
      {
         var clothesIds:Array;
         var avatarSvc:IAvatarService;
         var albumAvatarProxy:IAlbumAvatarProxy;
         var avatarInfo:AvatarInfo;
         var avatarSp:Sprite;
         var avatarMask:Sprite;
         var tipsContainer:* = param1;
         var size:Number = param2;
         var container:Sprite = new Sprite();
         if(!this.isAssembledCloth)
         {
            return container;
         }
         clothesIds = this._possessedRewards.map(function(param1:ActReward, ... rest):int
         {
            var _loc3_:* = MaterialCommonData.create(param1.rewardParams);
            return _loc3_.id;
         });
         avatarSvc = ServiceContainer.getService(IAvatarService);
         albumAvatarProxy = avatarSvc.getAlbumAvatarProxy(false);
         avatarInfo = new AvatarInfo();
         avatarInfo.setAvatarInfoWithString(clothesIds.join(";"));
         albumAvatarProxy.setAvatarInfoWithCustomParts(avatarInfo,SkinPosInfo.XIAN_SHI__XING_XIANG_KA_ALL);
         avatarSp = albumAvatarProxy.getSprite();
         container.addChild(avatarSp);
         avatarSp.x = 30 * (size / 60);
         avatarSp.y = 45 * (size / 60);
         avatarSp.scaleX = avatarSp.scaleY = 0.2 * (size / 60);
         avatarMask = new Sprite();
         avatarMask.graphics.beginFill(16711680);
         avatarMask.graphics.drawRect(0,0,size,size);
         avatarMask.graphics.endFill();
         container.addChild(avatarMask);
         container.mask = avatarMask;
         TipsManager.getInstance().removeTips(tipsContainer);
         TipsManager.getInstance().addClothesTips(tipsContainer,clothesIds.join(";"));
         return container;
      }
      
      public function tryFollowUpAction(param1:Function) : void
      {
         if(this._rewardType == ActRewardType.PET && this.getPetPrize().justOpen)
         {
            this.getPetPrize().applyOpen(param1);
         }
      }
      
      public function get isTypeItem() : Boolean
      {
         return this._rewardType == ActRewardType.ITEM;
      }
      
      public function get isTypePet() : Boolean
      {
         return this._rewardType == ActRewardType.PET;
      }
      
      public function get isTypeStrengthen() : Boolean
      {
         return this._rewardType == ActRewardType.STRENGTHEN;
      }
      
      public function get isTypeFusion() : Boolean
      {
         return this._rewardType == ActRewardType.FUSION_OR;
      }
      
      public function get isTypeCombo() : Boolean
      {
         return this._rewardType == ActRewardType.COMBO_AND;
      }
      
      public function get isTypeCompensate() : Boolean
      {
         return this._rewardType == ActRewardType.COMPENSATE;
      }
      
      public function get filter() : *
      {
         return this._filter;
      }
      
      public function get scItem() : StrengthenComboItem
      {
         return this._scItem;
      }
      
      private function get biStr() : String
      {
         return "b" + this.serverIndex;
      }
      
      protected function formatKey(param1:String) : String
      {
         return StringUtil.format(param1,this.serverIndex);
      }
      
      public function get fragmentCollection() : ActRewardFragmentCollection
      {
         return this._fragmentCollection;
      }
      
      public function isPriorTo(param1:ActReward) : Boolean
      {
         if(this.assignedPriority != param1.assignedPriority)
         {
            return this.assignedPriority < param1.assignedPriority;
         }
         if(this.hiddenPriority != param1.hiddenPriority)
         {
            return this.hiddenPriority < param1.hiddenPriority;
         }
         return this.index < param1.index;
      }
      
      protected function get assignedPriority() : int
      {
         return this.hiddenPriority;
      }
      
      final protected function get hiddenPriority() : int
      {
         if(this.isTypePet && this.getPetPrize().justOpen)
         {
            return -1;
         }
         if(this.hasAcquired() || this.hasClaimed)
         {
            return 1;
         }
         return 0;
      }
      
      internal function setCompensation() : ActReward
      {
         this._isCompensation = true;
         return this;
      }
      
      public function isCompensation() : Boolean
      {
         return this._isCompensation;
      }
   }
}

