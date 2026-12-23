// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import avmplus.getQualifiedClassName;
   import com.adobe.utils.StringUtil;
   import com.fairygui.GObject;
   import com.greensock.TweenLite;
   import com.greensock.easing.Back;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.tips.commands.ShowCustomTipsCommand;
   import mmo.common.utils.tips.commands.ShowFocusedArtTipsCommand;
   import mmo.common.utils.tips.commands.ShowLoadFileTipsCommand;
   import mmo.common.utils.tips.commands.ShowTipsCommand;
   import mmo.common.utils.tips.guide.GuidanceTips;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.battleconfig.entry.IBattleEntry;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.ClothAvatarTypes;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesModelType;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.loader.LoaderContainer;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.log.Log;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneCommandEvent;
   
   public class TipsManager extends Dictionary
   {
      
      private static var _instance:TipsManager;
      
      public static const DEFAULT_DELTA_X:Number = 15;
      
      public static const DEFAULT_DELTA_Y:Number = 15;
      
      private var _contentTable:Dictionary;
      
      private var _currentCommand:ISceneCommand;
      
      private var _duosStack:Array;
      
      private var lastPoint:Point;
      
      private var _isAutoRemove:Boolean = true;
      
      private var _guidanceTips:GuidanceTips;
      
      private var _contentTableAutoRemove:Dictionary;
      
      public function TipsManager(param1:SingletonEnforcer)
      {
         var self:TipsManager;
         var singletonEnforcer:SingletonEnforcer = param1;
         this.lastPoint = new Point(-1,-1);
         this._contentTableAutoRemove = new Dictionary();
         super();
         this._contentTable = new Dictionary(true);
         this._duosStack = [];
         self = this;
         if(ConfigReader.instance.debug)
         {
            SceneManager.getInstance().addEventListener(SceneManagerEvent.DISPOSED_SCENE,function(param1:*):*
            {
               var _loc2_:* = undefined;
               var _loc3_:Array = null;
               var _loc4_:DisplayObject = null;
               for(_loc2_ in _contentTable)
               {
                  if(_contentTableAutoRemove[_loc2_] != null)
                  {
                     if(InteractiveObject(_loc2_).stage == null)
                     {
                        _loc3_ = [];
                        _loc4_ = _loc2_;
                        while(_loc4_ != null)
                        {
                           _loc3_.push(_loc4_.name + "@" + getQualifiedClassName(_loc4_));
                           _loc4_ = _loc4_.parent;
                        }
                        Log.w("TipsManager" + "","leak: " + _loc3_.join("->"));
                     }
                  }
               }
            });
         }
      }
      
      public static function getInstance() : TipsManager
      {
         if(_instance == null)
         {
            _instance = new TipsManager(new SingletonEnforcer());
         }
         return _instance;
      }
      
      public static function addTipsAndClickListener(param1:InteractiveObject, param2:Function = null, param3:String = "", param4:uint = 0, param5:int = 0) : void
      {
         removeTipsAndClickListener(param1,param2);
         if(param1 == null)
         {
            return;
         }
         if(param2 != null)
         {
            param1.addEventListener(MouseEvent.CLICK,param2);
         }
         if(!StringUtil.isNullOrEmpty(param3))
         {
            getInstance().addTips(param1,param3,param4,param5);
         }
      }
      
      public static function removeTipsAndClickListener(param1:InteractiveObject, param2:Function = null) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 != null)
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
         }
         getInstance().removeTips(param1);
      }
      
      public function addGuideTips(param1:Number, param2:Number, param3:Function = null, param4:Boolean = false, param5:Boolean = false, param6:String = "", param7:Boolean = false) : void
      {
         var x:Number = param1;
         var y:Number = param2;
         var clickCallback:Function = param3;
         var grayBackground:Boolean = param4;
         var bubble:Boolean = param5;
         var bubbleText:String = param6;
         var lockScreen:Boolean = param7;
         if(this._guidanceTips != null)
         {
            this._guidanceTips.close();
         }
         this._guidanceTips = new GuidanceTips();
         this._guidanceTips.init(x,y,function():*
         {
            _guidanceTips.close();
            _guidanceTips = null;
            ActUtil.applyCallback(clickCallback);
         },grayBackground,bubble,bubbleText,lockScreen);
      }
      
      public function removeGuideTips() : void
      {
         if(this._guidanceTips != null)
         {
            this._guidanceTips.close();
            this._guidanceTips = null;
         }
      }
      
      public function addTips(param1:*, param2:String, param3:uint = 0, param4:int = 0, param5:Boolean = false) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("tips message null");
         }
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.removeTips(param1);
         this.addTipsToTable(new TipsInfo(param1,param2,param3,param4,null,TipsRemoveType.STOP_AND_REMOVE,param5,"TipsView"),this._isAutoRemove);
      }
      
      public function addComplexTips(param1:*, param2:String, param3:*, param4:uint = 0, param5:int = 0, param6:Boolean = false) : *
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("tips messageTitle null");
         }
         if(param3 == null)
         {
            throw new Error("tips messageContent null");
         }
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.addTipsToTable(new TipsInfoComplex(param1,param2,param3,param4,param5,param6,"TipsViewBig"),this._isAutoRemove);
      }
      
      public function addComplexTipsByRes(param1:*, param2:String, param3:String, param4:String, param5:uint = 0, param6:int = 0) : *
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("tipsByRes messageTitle null");
         }
         if(param3 == null)
         {
            throw new Error("tipsByRes messageContent null");
         }
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.addTipsToTable(new TipsInfoComplexByRes(param1,param2,param3,param4,param5,param6),this._isAutoRemove);
      }
      
      public function addCustomTips(param1:*, param2:DisplayObject, param3:Array = null, param4:uint = 0, param5:int = 9, param6:int = 9, param7:int = 0, param8:int = 1, param9:Function = null, param10:Boolean = true) : *
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("error:TipsManager says:自定义的Tips不能为空");
         }
         this.removeTips(param1);
         if(param1 instanceof GObject)
         {
            param1 = (param1 as GObject).displayObject;
         }
         this.addTipsToTable(new TipsInfoCustom(param1,param2,param3,param4,param7,ShowCustomTipsCommand,param8,param9),param10);
      }
      
      public function addFocusedArtTips(param1:*, param2:InteractiveObject, param3:uint = 0, param4:int = 0, param5:Boolean = false, param6:Point = null, param7:Function = null) : *
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("error:TipsManager says:自定义的Tips不能为空");
         }
         this.removeTips(param1);
         if(param1 instanceof GObject)
         {
            param1 = (param1 as GObject).displayObject;
         }
         this.setMouseEnable(param2,false);
         this.addTipsToTable(new TipsInfoFocusedArt(param1,param2,param3,param4,ShowFocusedArtTipsCommand,param5,param6,param7),this._isAutoRemove);
      }
      
      public function addLoadFileCustomTips(param1:*, param2:String, param3:String, param4:String = "", param5:Object = null, param6:ApplicationDomain = null, param7:uint = 0, param8:Boolean = false) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("tips customFile null");
         }
         if(param3 == null)
         {
            throw new Error("tips customResClass null");
         }
         if(param6 == null)
         {
            param6 = ApplicationDomainGetter.getTempDomain();
         }
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.addTipsToTable(new TipsInfoLoadFile(param1,param2,param3,param5,param6,param7,ShowLoadFileTipsCommand,param8,param4));
      }
      
      public function addClothesTips(param1:*, param2:String, param3:ApplicationDomain = null, param4:Boolean = false, param5:Boolean = false, param6:Boolean = false, param7:Boolean = true, param8:int = 0) : void
      {
         var _loc12_:Clothes = null;
         var _loc13_:Array = null;
         var _loc14_:ClothesParts = null;
         var _loc16_:int = 0;
         var _loc17_:int = 0;
         var _loc18_:Array = null;
         var _loc19_:int = 0;
         var _loc20_:AvatarInfo = null;
         var _loc21_:Array = null;
         var _loc22_:Array = null;
         var _loc23_:int = 0;
         if(param1 == null)
         {
            return;
         }
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         var _loc9_:IClothesService = ServiceContainer.getService(IClothesService);
         if(param2.split(";").length == 1)
         {
            _loc17_ = int(param2);
            if(_loc9_.getClothesDataById(_loc17_).clothAvatarType == ClothAvatarTypes.TOU_XIANG_KUANG)
            {
               this.addLoadFileCustomTips(param1,"tips/avatartips","mmo.res.customtips.AvatarTipsHeadIconBorder_Res","AvatarTipsHeadIconBorder",{"id":_loc17_},param3);
               return;
            }
         }
         if(param5 == false)
         {
            _loc18_ = param2.split(";");
            _loc16_ = 0;
            while(_loc16_ < _loc18_.length)
            {
               _loc19_ = int(_loc18_[_loc16_]);
               if(_loc19_ > 0)
               {
                  if(_loc9_.getClothesDataById(_loc19_).modelType == ClothesModelType.POPULAR_MODEL)
                  {
                     param5 = true;
                  }
               }
               _loc16_++;
            }
         }
         if(param6)
         {
            if(param5)
            {
               _loc20_ = _loc9_.getAvatarInfoByModelType(ClothesModelType.POPULAR_MODEL);
            }
            else
            {
               _loc20_ = _loc9_.getAvatarInfoByModelType(ClothesModelType.CLASSICAL_MODEL);
            }
            if(_loc20_ != null)
            {
               _loc21_ = StringUtil.split2IntegerArray(_loc20_.toString(),";");
               _loc22_ = param2.split(";");
               _loc22_ = _loc21_.concat(_loc22_);
               param2 = _loc22_.join(";");
            }
         }
         if(param4)
         {
            this.addLoadFileCustomTips(param1,"tips/avatartips","mmo.res.customtips.AvatarTipsView_Res","AvatarTipsView",{
               "ids":param2,
               "isNew":param5,
               "needNewbeeCloth":param7
            },param3,0,true);
            return;
         }
         var _loc10_:Array = param2.split(";");
         if(_loc10_ == null)
         {
            _loc10_ = [];
         }
         var _loc11_:int = int(_loc10_.length);
         var _loc15_:Boolean = false;
         _loc16_ = 0;
         while(_loc16_ < _loc11_)
         {
            _loc12_ = _loc9_.getClothesDataById(int(_loc10_[_loc16_]));
            _loc13_ = _loc12_.parts;
            _loc23_ = 0;
            while(_loc23_ < _loc13_.length)
            {
               _loc14_ = _loc13_[_loc23_];
               if(SkinPosInfo.FEN_LEI_BEI_JING.indexOf(_loc14_.clothesPos) >= 0 || SkinPosInfo.FEN_LEI_QIAN_JING.indexOf(_loc14_.clothesPos) >= 0)
               {
                  _loc15_ = true;
                  break;
               }
               _loc23_++;
            }
            if(_loc15_)
            {
               break;
            }
            _loc16_++;
         }
         if(param8 == 1)
         {
            _loc15_ = true;
         }
         if(param8 == -1)
         {
            _loc15_ = false;
         }
         if(_loc15_)
         {
            this.addLoadFileCustomTips(param1,"tips/avatartips","mmo.res.customtips.AvatarTipsView_Res","AvatarTipsView",{
               "ids":param2,
               "isNew":param5,
               "needNewbeeCloth":param7
            },param3,0,true);
         }
         else
         {
            this.addLoadFileCustomTips(param1,"tips/avatartips","mmo.res.customtips.AvatarTipsSmallView_Res","AvatarTipsSmallView",{
               "ids":param2,
               "isNew":param5,
               "needNewbeeCloth":param7
            },param3,0,false);
         }
      }
      
      public function addClothesPosterTips(param1:*, param2:int, param3:ApplicationDomain = null) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.addLoadFileCustomTips(param1,"tips/avatartips","mmo.res.customtips.AvatarTipsPoster_Res","AvatarTipsPoster",{"posterId":param2},param3,0,true);
      }
      
      public function addNickNameCardTips(param1:*, param2:int, param3:ApplicationDomain = null) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.addLoadFileCustomTips(param1,"tips/nickcardtips","mmo.res.customtips.NickNameCardTipsView_Res","NickNameCardTipsView",{"id":param2},param3,0,false);
      }
      
      public function addChatBubbleTips(param1:*, param2:int, param3:ApplicationDomain = null) : void
      {
         this.addLoadFileCustomTips(param1,"tips/nickcardtips","mmo.res.customtips.NickNameCardTipsView_Res","ChatBubbleTipsView",{"id":param2},param3,0,false);
      }
      
      public function addPetIconTips(param1:*, param2:int, param3:Boolean = false, param4:Object = null, param5:ApplicationDomain = null) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         param4 = Boolean(param4) ? param4 : {};
         param4["raceId"] = param2;
         param4["poster"] = param3;
         this.addLoadFileCustomTips(param1,"tips/peticontips","mmo.res.customtips.PetIconTips_Res","PetIconTips",param4,param5,0,true);
      }
      
      public function addBattleLoadingStyleTips(param1:*, param2:int, param3:Object = null, param4:ApplicationDomain = null, param5:uint = 0) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         param3 = Boolean(param3) ? param3 : {};
         param3["styleId"] = param2;
         this.addLoadFileCustomTips(param1,"tips/battlestyletips","mmo.res.customtips.BattleLoadingStyleTips_Res","BattleLoadingStyleTips",param3,param4,param5,true);
      }
      
      public function addBattleBackgroundTips(param1:*, param2:int, param3:Object = null, param4:ApplicationDomain = null, param5:uint = 0) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         param3 = Boolean(param3) ? param3 : {};
         param3["id"] = param2;
         this.addLoadFileCustomTips(param1,"tips/battlebackgroundtips","mmo.res.customtips.BattleBackgroundTips_Res","BattleBackgroundTips",param3,param4,param5,true);
      }
      
      public function addSkinUsedTips(param1:*, param2:int) : void
      {
         var _loc7_:int = 0;
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         var _loc3_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         var _loc4_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc5_:Array = _loc3_.getSuitableRaceIdBySkinId(param2);
         var _loc6_:Array = [];
         for each(_loc7_ in _loc5_)
         {
            _loc6_.push(_loc4_.getDataItemByRaceId(_loc7_).orgName);
         }
         this.addComplexTips(param1,ActUtil.getPetNameByRaceId(param2),"皮肤特效(适用于" + _loc6_.join(",") + ")");
      }
      
      public function addBattleCardFaceTips(param1:*, param2:int, param3:Object = null, param4:ApplicationDomain = null, param5:uint = 0) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         param3 = Boolean(param3) ? param3 : {};
         param3["styleId"] = param2;
         this.addLoadFileCustomTips(param1,"tips/battlecardfacetips","mmo.res.customtips.BattleCardFaceTips_Res","BattleCardFaceTips",param3,param4,param5,true);
      }
      
      private function addBattleEntryLikedTips(param1:*, param2:String, param3:String, param4:Boolean) : void
      {
         this.removeTips(param1);
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.addTipsToTable(new TipsInfoFocusedBattleEntry(param1,param2,param3,param4),this._isAutoRemove);
      }
      
      public function addBattleEntryTips(param1:*, param2:IBattleEntry) : void
      {
         this.addBattleEntryLikedTips(param1,param2.name,param2.desc,false);
      }
      
      public function addBattleEntryRelatedComplexTips(param1:*, param2:String, param3:String) : void
      {
         this.addBattleEntryLikedTips(param1,param2,param3,true);
      }
      
      private function setMouseEnable(param1:InteractiveObject, param2:Boolean) : void
      {
         param1.mouseEnabled = param2;
         if(param1 is DisplayObjectContainer)
         {
            DisplayObjectContainer(param1).mouseChildren = param2;
         }
      }
      
      public function removeTips(param1:*) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         this.removeTipsR(param1);
      }
      
      private function removeTipsR(param1:InteractiveObject) : void
      {
         var tipsInfo:TipsInfo = null;
         var content:InteractiveObject = param1;
         var removeTipsCascade:Function = function(param1:DisplayObjectContainer):void
         {
            var _loc3_:DisplayObject = null;
            var _loc2_:int = 0;
            while(_loc2_ < param1.numChildren)
            {
               _loc3_ = param1.getChildAt(_loc2_);
               if(_loc3_ != null)
               {
                  if(_loc3_ is InteractiveObject)
                  {
                     removeTipsR(_loc3_ as InteractiveObject);
                  }
                  if(_loc3_ is DisplayObjectContainer && DisplayObjectContainer(_loc3_).mouseChildren)
                  {
                     removeTipsCascade(_loc3_ as DisplayObjectContainer);
                  }
               }
               _loc2_++;
            }
         };
         if(this._contentTable[content] != null)
         {
            tipsInfo = this._contentTable[content];
            content.removeEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
            content.removeEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
            content.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
            content.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
            this.cancelCurrentCommand();
            this.removeDuo(this.findDuoByTarget(content));
            if(tipsInfo is TipsInfoFocused)
            {
               this.setMouseEnable(TipsInfoFocused(tipsInfo).tips,false);
               removeTipsCascade(TipsInfoFocused(tipsInfo).tips as DisplayObjectContainer);
            }
            this._contentTable[content] = null;
            delete this._contentTable[content];
            delete this._contentTableAutoRemove[content];
         }
      }
      
      private function checkHasChild(param1:DisplayObject, param2:DisplayObject) : Boolean
      {
         var _loc6_:DisplayObject = null;
         if(!(param1 is DisplayObjectContainer))
         {
            return false;
         }
         var _loc3_:* = param1 as DisplayObjectContainer;
         var _loc4_:int = int(_loc3_.numChildren);
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_.getChildAt(_loc5_) as DisplayObject;
            if(_loc6_ != null)
            {
               if(_loc6_ == param2)
               {
                  return true;
               }
               if(_loc6_ is DisplayObjectContainer)
               {
                  if(this.checkHasChild(DisplayObjectContainer(_loc6_),param2))
                  {
                     return true;
                  }
               }
            }
            _loc5_++;
         }
         return false;
      }
      
      public function getTipsTargetPosition(param1:DisplayObject, param2:TipsInfo) : Point
      {
         var _loc3_:Number = Number(LoaderContainer.instance.stage.mouseX);
         var _loc4_:Number = Number(LoaderContainer.instance.stage.mouseY);
         if(param2 is TipsInfoLoadFile && TipsInfoLoadFile(param2).isConstPoint)
         {
            return new Point();
         }
         if(param2 is TipsInfoComplex || param2 is TipsInfoCustom || param2 is TipsInfoLoadFile)
         {
            return this.calculatePoint(param2.content,param1);
         }
         if(param2 is TipsInfoFocused)
         {
            if(TipsInfoFocused(param2).fixedTipPosPt != null)
            {
               return TipsInfoFocused(param2).fixedTipPosPt;
            }
            return this.calculateFocusedArtPoint(param2.content,param1);
         }
         return new Point(_loc3_,_loc4_ - DEFAULT_DELTA_Y);
      }
      
      public function clearAllTips() : void
      {
         this.cancelCurrentCommand();
         this._duosStack.forEach(function(param1:TipsDuo, ... rest):void
         {
            if(Boolean(param1))
            {
               removeSpecificDuo(param1);
            }
         });
         this._duosStack = [];
      }
      
      private function removeDuo(param1:TipsDuo) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.removeSpecificDuo(param1);
         var _loc2_:int = this._duosStack.indexOf(param1);
         if(_loc2_ >= 0)
         {
            this._duosStack.splice(_loc2_,1);
         }
      }
      
      private function removeSpecificDuo(param1:TipsDuo) : void
      {
         if(param1.target != null)
         {
            param1.target.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
         }
         if(param1.tips != null)
         {
            param1.tips.removeEventListener(MouseEvent.ROLL_OUT,this.onRollOutTips);
            if(param1.tips.parent != null)
            {
               switch(param1.removeType)
               {
                  case TipsRemoveType.NORMAL_REMOVE:
                     param1.tips.parent.removeChild(param1.tips);
                     break;
                  default:
                     this.removeDisplayObject(param1.tips);
               }
            }
         }
         param1.dispose();
      }
      
      private function cancelCurrentCommand() : void
      {
         var _loc2_:TipsDuo = null;
         if(this._currentCommand != null)
         {
            this._currentCommand.cancel();
            this.removeCurrentCommand();
         }
         var _loc1_:int = this._duosStack.length - 1;
         while(_loc1_ >= 0)
         {
            _loc2_ = this._duosStack[_loc1_];
            if(_loc2_.isProcessing())
            {
               _loc2_.dispose();
               this._duosStack.splice(_loc1_,1);
            }
            _loc1_--;
         }
      }
      
      private function removeCurrentCommand() : void
      {
         if(Boolean(this._currentCommand))
         {
            this._currentCommand.removeEventListener(SceneCommandEvent.SUCCEED,this.onShowTipsSucc);
            this._currentCommand = null;
         }
      }
      
      private function removeDisplayObject(param1:DisplayObject) : Boolean
      {
         var _loc2_:DisplayObjectContainer = null;
         if(param1 == null)
         {
            return false;
         }
         if(param1.parent != null)
         {
            _loc2_ = param1.parent;
            _loc2_.removeChild(param1);
            return true;
         }
         return false;
      }
      
      private function addTipsToTable(param1:TipsInfo, param2:Boolean = true) : void
      {
         var _loc3_:DisplayObject = param1.content;
         if(_loc3_ == null)
         {
            return;
         }
         if(this._contentTable[_loc3_] == null || this._contentTable[_loc3_] == undefined)
         {
            this._contentTable[_loc3_] = param1;
            _loc3_.addEventListener(MouseEvent.ROLL_OVER,this.onRollOver,false,0,true);
            _loc3_.addEventListener(MouseEvent.ROLL_OUT,this.onRollOut,false,0,true);
            if(param2)
            {
               this._contentTableAutoRemove[_loc3_] = _loc3_;
               _loc3_.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage,false,0,true);
            }
         }
      }
      
      private function onRollOver(param1:MouseEvent) : void
      {
         var _loc2_:InteractiveObject = InteractiveObject(param1.currentTarget);
         var _loc3_:TipsDuo = this.findDuoByTarget(_loc2_);
         if(_loc3_ != null)
         {
            return;
         }
         var _loc4_:TipsInfo = this._contentTable[_loc2_] as TipsInfo;
         if(_loc4_ == null)
         {
            return;
         }
         var _loc5_:TipsDuo = new TipsDuo(_loc2_,_loc4_.tipsRemoveType);
         var _loc6_:TipsDuo = this.findLatestDuo();
         if(!(Boolean(_loc6_) && Boolean(!_loc6_.isProcessing()) && this.checkHasChild(_loc6_.tips,_loc2_)))
         {
            this.clearAllTips();
         }
         this._duosStack.push(_loc5_);
         var _loc7_:Object = {};
         _loc7_.info = _loc4_;
         _loc7_.target = _loc2_;
         var _loc8_:Class = _loc4_.showTipsCommand;
         if(_loc8_ == null)
         {
            _loc8_ = ShowTipsCommand as Class;
         }
         this._currentCommand = new _loc8_() as ISceneCommand;
         this._currentCommand.addEventListener(SceneCommandEvent.SUCCEED,this.onShowTipsSucc,false,0,true);
         this._currentCommand.execute(_loc7_);
      }
      
      private function onRollOut(param1:MouseEvent) : void
      {
         var _loc3_:TipsInfo = null;
         this.cancelCurrentCommand();
         var _loc2_:TipsDuo = this.findLatestDuo();
         if(Boolean(_loc2_) && _loc2_.target == param1.currentTarget)
         {
            _loc3_ = this._contentTable[_loc2_.target];
            if(_loc3_ is TipsInfoFocused)
            {
               this.checkFocusedRemove(param1);
            }
            else
            {
               this.removeDuo(_loc2_);
            }
         }
      }
      
      public function onRollOutTips(param1:MouseEvent) : void
      {
         this.cancelCurrentCommand();
         this.checkFocusedRemove(param1,param1.currentTarget);
      }
      
      private function checkFocusedRemove(param1:MouseEvent, param2:Object = null) : void
      {
         var _loc5_:TipsDuo = null;
         var _loc6_:TipsInfo = null;
         var _loc3_:TipsDuo = this.findLatestDuo();
         if(!_loc3_)
         {
            return;
         }
         if(_loc3_.tips == param2)
         {
            this.removeDuo(_loc3_);
         }
         var _loc4_:int = this._duosStack.length - 1;
         while(_loc4_ >= 0)
         {
            _loc5_ = this._duosStack[_loc4_];
            _loc6_ = this._contentTable[_loc5_.target];
            if(_loc6_ is TipsInfoFocused)
            {
               if(_loc5_.tips.hitTestPoint(param1.stageX,param1.stageY,false))
               {
                  return;
               }
               this.removeDuo(_loc5_);
            }
            else
            {
               this.removeDuo(_loc5_);
            }
            _loc4_--;
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         var _loc2_:InteractiveObject = param1.target as InteractiveObject;
         this.removeTips(_loc2_);
      }
      
      private function onShowTipsSucc(param1:SceneCommandEvent) : void
      {
         var _loc2_:Object = param1.params;
         var _loc3_:TipsDuo = this.findDuoByTarget(_loc2_["target"]);
         if(_loc3_ == null || !_loc3_.isProcessing())
         {
            return;
         }
         this.removeCurrentCommand();
         _loc3_.setTips(_loc2_["tips"]);
         if(this._contentTable[_loc3_.target] is TipsInfoFocused)
         {
            this.setMouseEnable(_loc3_.tips as InteractiveObject,true);
            _loc3_.tips.addEventListener(MouseEvent.ROLL_OUT,this.onRollOutTips);
         }
         else
         {
            if(_loc3_.tips is InteractiveObject)
            {
               InteractiveObject(_loc3_.tips).mouseEnabled = false;
            }
            _loc3_.target.addEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
            this.lastPoint.x = LoaderContainer.instance.stage.mouseX;
            this.lastPoint.y = LoaderContainer.instance.stage.mouseY;
         }
         InteractUtil.applyCallback(TipsInfo(_loc2_["info"]).afterShown);
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         var e:MouseEvent = param1;
         this._duosStack.forEach(function(param1:TipsDuo, ... rest):void
         {
            var _loc5_:Point = null;
            if(param1.isProcessing() || param1.target == null)
            {
               return;
            }
            var _loc3_:TipsInfo = _contentTable[param1.target] as TipsInfo;
            var _loc4_:Point = getTipsTargetPosition(param1.tips,_loc3_);
            if(_loc3_ is TipsInfoComplex || _loc3_ is TipsInfoCustom || _loc3_ is TipsInfoLoadFile)
            {
               _loc5_ = new Point(param1.tips.x,param1.tips.y);
               if(Point.distance(_loc5_,_loc4_) > 30)
               {
                  TweenLite.killTweensOf(param1.tips);
                  TweenLite.to(param1.tips,0.2,{
                     "x":_loc4_.x,
                     "y":_loc4_.y,
                     "ease":Back.easeOut
                  });
                  return;
               }
            }
            param1.tips.x = _loc4_.x;
            param1.tips.y = _loc4_.y;
         });
      }
      
      private function calculatePoint(param1:InteractiveObject, param2:DisplayObject) : Point
      {
         var _loc3_:Number = Number(LoaderContainer.instance.stage.mouseX);
         var _loc4_:Number = Number(LoaderContainer.instance.stage.mouseY);
         var _loc5_:Number = _loc3_ + DEFAULT_DELTA_X;
         var _loc6_:Number = _loc4_ + DEFAULT_DELTA_Y;
         var _loc7_:Number = LoaderContainer.stageWidth - 3;
         var _loc8_:Number = LoaderContainer.stageHeight - 3;
         var _loc9_:Rectangle = DisplayUtil.getActualBounds(param2);
         var _loc10_:Number = param2.width + _loc9_.x;
         var _loc11_:Number = param2.height + _loc9_.y;
         if(_loc5_ + _loc10_ > _loc7_)
         {
            _loc5_ = _loc3_ - DEFAULT_DELTA_X - _loc10_;
         }
         if(_loc6_ + _loc11_ > _loc8_)
         {
            _loc6_ = _loc8_ - DEFAULT_DELTA_Y - _loc11_;
         }
         var _loc12_:Rectangle = param2.getRect(param2);
         if(_loc12_.topLeft.x + _loc5_ < 0)
         {
            _loc5_ = DEFAULT_DELTA_X - _loc12_.topLeft.x;
         }
         if(_loc9_.width >= LoaderContainer.stageWidth)
         {
            _loc5_ = (LoaderContainer.stageWidth - _loc9_.width) / 2 - _loc9_.x;
         }
         if(_loc9_.height >= LoaderContainer.stageHeight)
         {
            _loc6_ = (LoaderContainer.stageHeight - _loc9_.height) / 2 - _loc9_.y;
         }
         return new Point(_loc5_,_loc6_);
      }
      
      private function calculateFocusedArtPoint(param1:InteractiveObject, param2:DisplayObject) : Point
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc9_:Boolean = false;
         var _loc3_:Number = Number(LoaderContainer.instance.stage.mouseX);
         var _loc4_:Number = Number(LoaderContainer.instance.stage.mouseY);
         var _loc7_:Rectangle = param2.getBounds(param2);
         if(_loc7_.width >= LoaderContainer.stageWidth)
         {
            _loc5_ = (LoaderContainer.stageWidth - _loc7_.width) / 2 - _loc7_.x;
         }
         else
         {
            _loc5_ = _loc3_ - 0.5 * _loc7_.width;
            _loc5_ = Math.max(_loc7_.left,_loc5_);
            _loc5_ = Math.min(LoaderContainer.stageWidth - _loc7_.right,_loc5_);
         }
         if(_loc7_.height >= LoaderContainer.stageHeight)
         {
            _loc6_ = (LoaderContainer.stageHeight - _loc7_.height) / 2 - _loc7_.y;
         }
         else
         {
            _loc6_ = _loc4_ - 0.95 * _loc7_.height;
            _loc6_ = Math.max(_loc7_.left,_loc6_);
            _loc6_ = Math.min(LoaderContainer.stageHeight - _loc7_.bottom,_loc6_);
         }
         var _loc8_:GObject = GObject.cast(param2);
         if(Boolean(_loc8_))
         {
            _loc9_ = _loc8_.maxWidth > 0 && _loc7_.width > _loc8_.maxWidth;
            if(_loc9_)
            {
               if(_loc5_ + _loc7_.left < 0)
               {
                  _loc5_ -= _loc5_ + _loc7_.left;
               }
               else if(_loc5_ + _loc7_.left + _loc8_.maxWidth > LoaderContainer.stageWidth)
               {
                  _loc5_ -= _loc5_ + _loc7_.left + _loc8_.maxWidth - LoaderContainer.stageWidth;
               }
            }
            _loc9_ = _loc8_.maxHeight > 0 && _loc7_.height > _loc8_.maxHeight;
            if(_loc9_)
            {
               if(_loc6_ + _loc7_.top < 0)
               {
                  _loc6_ -= _loc6_ + _loc7_.top;
               }
               else if(_loc6_ + _loc7_.top + _loc8_.maxHeight > LoaderContainer.stageHeight)
               {
                  _loc6_ -= _loc6_ + _loc7_.top + _loc8_.maxHeight - LoaderContainer.stageHeight;
               }
            }
         }
         return new Point(_loc5_,_loc6_);
      }
      
      private function findDuoByTarget(param1:InteractiveObject) : TipsDuo
      {
         var _loc3_:TipsDuo = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._duosStack.length)
         {
            _loc3_ = this._duosStack[_loc2_];
            if(Boolean(_loc3_.target) && _loc3_.target == param1)
            {
               return _loc3_;
            }
            _loc2_++;
         }
         return null;
      }
      
      private function findDuoByTips(param1:DisplayObject) : TipsDuo
      {
         var _loc3_:TipsDuo = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._duosStack.length)
         {
            _loc3_ = this._duosStack[_loc2_];
            if(_loc3_.tips == param1)
            {
               return _loc3_;
            }
            _loc2_++;
         }
         return null;
      }
      
      private function findLatestDuo() : TipsDuo
      {
         if(this._duosStack.length > 0)
         {
            return this._duosStack[this._duosStack.length - 1];
         }
         return null;
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
