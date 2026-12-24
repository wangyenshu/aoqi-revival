// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.xpanel
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import flash.geom.Matrix;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ICacheablePanel;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.scene.SceneManager;
   import mmo.region.Translator;
   
   public class XPanel extends InteractDialogBase implements ICacheablePanel
   {
      
      protected static const OPT_REG_ARROW:uint = 1;
      
      protected static const OPT_REG_SERVICE:uint = 2;
      
      protected static const OPT_REG_CEVENT:uint = 4;
      
      protected static const OPT_REG_SCENE:uint = 8;
      
      protected static const OPT_REG_NEW_ACT:uint = 16;
      
      protected static const OPT_REG_CHALLENGE_INTERFACE:uint = 32;
      
      protected static const OPT_REG_JUMP_URL:uint = 64;
      
      protected static const OPT_DO_NOT_ADD_RES_TO_THIS:uint = 536870912;
      
      protected static const OPT_ATTACH_RES_TO_BINDER:uint = 1073741824;
      
      protected static const OPT_MATERIAL_TIPS:uint = 2147483648;
      
      private static const VIEW_VECTOR_MAP:Object = {
         "mc":Vector.<MovieClip>,
         "sp":Vector.<Sprite>,
         "txt":Vector.<TextField>,
         "btn":Vector.<SimpleButton>
      };
      
      private var _binder:EventBinder;
      
      private var _options:uint;
      
      private var _resX:MovieClip;
      
      private var _lock:Sprite = null;
      
      public function XPanel(param1:String, param2:String, param3:uint = 0)
      {
         super(param1,param2);
         this._binder = new EventBinder();
         this._options = param3;
      }
      
      private static function getInteractHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      private static function getErrorMessage(param1:Array) : String
      {
         var _loc2_:Array = param1.concat();
         if(param1[0] is DisplayObject)
         {
            _loc2_[0] = DisplayObject(param1[0]).name;
         }
         return "Can not find " + _loc2_.join(" -> ");
      }
      
      protected static function excuteAsClick(param1:uint, param2:String) : void
      {
         executeAsClick(param1,param2);
      }
      
      protected static function executeAsClick(param1:uint, param2:String) : void
      {
         switch(param1)
         {
            case OPT_REG_ARROW:
               onClickArrow(param2);
               break;
            case OPT_REG_SERVICE:
               onClickService(param2);
               break;
            case OPT_REG_CEVENT:
               onClickCEvent(param2);
               break;
            case OPT_REG_SCENE:
               onClickScene(param2);
               break;
            case OPT_REG_NEW_ACT:
               onClickNewAct(param2);
               break;
            default:
               throw new Error("Not support option: " + param1);
         }
      }
      
      protected static function executeAsClickAuto(param1:String) : void
      {
         var buttonName:String = param1;
         var checkExecuteT:Function = function(param1:String, param2:uint):Boolean
         {
            if(buttonName.indexOf(param1) == 0)
            {
               executeAsClick(param2,buttonName);
               return true;
            }
            return false;
         };
         if(Boolean(checkExecuteT("btnArrow",OPT_REG_ARROW)))
         {
            return;
         }
         if(Boolean(checkExecuteT("btnService",OPT_REG_SERVICE)))
         {
            return;
         }
         if(Boolean(checkExecuteT("btnCEvent",OPT_REG_CEVENT)))
         {
            return;
         }
         if(Boolean(checkExecuteT("btnScene",OPT_REG_SCENE)))
         {
            return;
         }
         if(Boolean(checkExecuteT("btnNewAct",OPT_REG_NEW_ACT)))
         {
            return;
         }
         throw new Error("Invalid buttonName: " + buttonName);
      }
      
      private static function onClickArrow(param1:String) : void
      {
         ModalDialogManager.getInstance().clearAll();
         getInteractHelper().addGuideArrowByKey(param1.split("_")[1],true);
      }
      
      private static function onClickService(param1:String) : void
      {
         var strs:Array = null;
         var onServiceOk:Function = null;
         var buttonName:String = param1;
         onServiceOk = function(param1:IService, param2:Object):void
         {
            ProgressFullSprite.close();
            (param1[strs[2]] as Function).apply(null,strs.slice(3));
         };
         strs = buttonName.split("_");
         var strF:String = strs[0];
         if(strF.charAt(strF.length - 1) == "C")
         {
            ModalDialogManager.getInstance().clearAll();
         }
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(strs[1],onServiceOk);
      }
      
      private static function onClickCEvent(param1:String) : void
      {
         var _loc12_:String = null;
         var _loc2_:int = param1.indexOf("_");
         var _loc3_:String = param1.substring(0,_loc2_);
         var _loc4_:String = _loc3_.replace("btnCEvent","");
         var _loc5_:int = 1;
         if(_loc4_.length > 0)
         {
            _loc12_ = _loc4_.replace("C","");
            if(_loc12_.length > 0)
            {
               _loc5_ = int(_loc12_);
               if(_loc5_ < 1)
               {
                  _loc5_ = 1;
               }
            }
         }
         var _loc6_:Array = new Array(_loc5_);
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_.length)
         {
            _loc6_[_loc7_] = "_";
            _loc7_++;
         }
         var _loc8_:String = _loc6_.join("");
         var _loc9_:Array = param1.substring(_loc2_ + 1).split(_loc8_);
         var _loc10_:String = _loc9_.length > 1 ? _loc9_.slice(1).join(_loc8_) : null;
         var _loc11_:CommonEvent = null;
         if(_loc10_ != null)
         {
            if(_loc10_.charAt(0) == "{" && _loc10_.charAt(_loc10_.length - 1) == "}")
            {
               _loc11_ = new CommonEvent(_loc9_[0],JSON.parse(_loc10_));
            }
         }
         if(_loc11_ == null)
         {
            _loc11_ = new CommonEvent(_loc9_[0],_loc10_);
         }
         if(_loc4_.indexOf("C") != -1)
         {
            ModalDialogManager.getInstance().clearAll();
         }
         CommonEventDispatcher.instance.dispatchEvent(_loc11_);
      }
      
      private static function onClickScene(param1:String) : void
      {
         SceneManager.getInstance().loadScene(param1.split("_").slice(1).join("_"));
      }
      
      private static function onClickNewAct(param1:String) : void
      {
         var strs:Array = null;
         var strL:String = null;
         var onServiceOk:Function = null;
         var buttonName:String = param1;
         onServiceOk = function(param1:INewActivityService, param2:Object):void
         {
            ProgressFullSprite.close();
            if(strL != null)
            {
               if(strL.charAt(0) == "{" && strL.charAt(strL.length - 1) == "}")
               {
                  param1.loadAndInitNormalActivity(strs[1],JSON.parse(strL));
                  return;
               }
            }
            param1.loadAndInitNormalActivity(strs[1],strL);
         };
         strs = buttonName.split("_");
         var strF:String = strs[0];
         strL = strs.length > 2 ? strs.slice(2).join("_") : null;
         if(strF.charAt(strF.length - 1) == "C")
         {
            ModalDialogManager.getInstance().clearAll();
         }
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INewActivityService,onServiceOk);
      }
      
      public function showFromCache() : void
      {
         if(this._resX == null)
         {
            throw new Error("No cache of res, why call this function ?");
         }
         DisplayUtil.play(this._resX);
         showHelper(this._resX);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         if(param1 == null)
         {
            throw new Error("res is null, please check the url and cls !");
         }
         _res = this._resX = param1;
         if(!this.match(OPT_DO_NOT_ADD_RES_TO_THIS))
         {
            if(param1.parent != this)
            {
               this.addChild(param1);
            }
         }
         if(this.match(OPT_ATTACH_RES_TO_BINDER))
         {
            this._binder.attachDisplayObject(param1);
         }
         if(this.match(OPT_REG_CHALLENGE_INTERFACE))
         {
            getInteractHelper().challengeInterfacePack(param1);
         }
         _setResPacker = new SetResPacker(this._res);
      }
      
      override protected function initClickHelper() : void
      {
         var _loc2_:String = null;
         var _loc3_:Function = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         _clickHelper = new ClickHelper(_res);
         _clickHelper.setStateButtonEnbale(false);
         _clickHelper.regClickFunc("btnClose",removeFromStage);
         var _loc1_:Object = new Object();
         this.initClickMapByOptions(_loc1_);
         this.initClickMap(_loc1_);
         for(_loc2_ in _loc1_)
         {
            _loc3_ = _loc1_[_loc2_];
            _loc4_ = _loc2_;
            if(_loc3_ != null)
            {
               _loc5_ = null;
               if(_loc2_.length > 0 && _loc2_.charAt(0) == "~")
               {
                  _loc6_ = _loc2_.indexOf("~",1);
                  if(_loc6_ != -1)
                  {
                     _loc5_ = _loc2_.substring(1,_loc6_);
                     _loc4_ = _loc2_.substring(_loc6_ + 1);
                  }
               }
               if(_loc5_ != null)
               {
                  this.regClickHelperByFlag(_loc5_,_loc4_,_loc3_);
               }
               else if(_loc3_.length != 0)
               {
                  _clickHelper.regRegexFunc(_loc4_,_loc3_);
               }
               else
               {
                  _clickHelper.regClickFunc(_loc4_,_loc3_);
               }
            }
         }
      }
      
      private function initClickMapByOptions(param1:Object) : void
      {
         if(this.match(OPT_REG_ARROW))
         {
            param1["btnArrow_[a-zA-Z0-9]+"] = onClickArrow;
         }
         if(this.match(OPT_REG_SERVICE))
         {
            param1["btn(Get){0,1}Service(C){0,1}(_[a-zA-Z0-9]+)+"] = onClickService;
         }
         if(this.match(OPT_REG_CEVENT))
         {
            param1["btnCEvent(C){0,1}([0-9]+){0,1}(_[a-zA-Z0-9]+)+"] = onClickCEvent;
         }
         if(this.match(OPT_REG_SCENE))
         {
            param1["btnScene(_[a-zA-Z0-9]+)+"] = onClickScene;
         }
         if(this.match(OPT_REG_NEW_ACT))
         {
            param1["btnNewAct(C){0,1}(_[a-zA-Z0-9]+)+"] = onClickNewAct;
         }
         if(this.match(OPT_REG_JUMP_URL))
         {
            param1["btnJumpUrl(_[a-zA-Z0-9]+)+"] = this.onClickJumpUrl;
         }
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      private function regClickHelperByFlag(param1:String, param2:String, param3:Function) : void
      {
         var flag:String = param1;
         var buttonName:String = param2;
         var func:Function = param3;
         if(flag.match(/[NIT_]+/) == null)
         {
            throw new Error("Not support flag \"" + flag + "\"");
         }
         if(flag == "_")
         {
            _clickHelper.regClickFunc(buttonName,func);
            return;
         }
         _clickHelper.regRegexFuncWithTarget(buttonName,function(param1:DisplayObject):*
         {
            var _loc2_:* = [];
            var _loc3_:DisplayObject = param1;
            var _loc4_:int = 0;
            while(_loc4_ < flag.length)
            {
               switch(flag.charAt(_loc4_))
               {
                  case "_":
                     break;
                  case "I":
                     _loc2_.push(_loc3_.name.split("_")[1]);
                     break;
                  case "N":
                     _loc2_.push(_loc3_.name);
                     break;
                  case "T":
                     _loc2_.push(_loc3_);
               }
               _loc3_ = _loc3_.parent;
               _loc4_++;
            }
            func.apply(null,_loc2_);
         });
      }
      
      override protected function addLisenters() : void
      {
         super.addLisenters();
         if(this.match(OPT_MATERIAL_TIPS))
         {
            TipsHelper.addSingleConainerMaterialsTips(_res,true);
         }
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         this._binder.unBindAll();
      }
      
      private function match(param1:uint) : Boolean
      {
         return (this._options & param1) != 0;
      }
      
      protected function getSpecRoot() : MovieClip
      {
         return _res;
      }
      
      final protected function bind(param1:IEventDispatcher, param2:String, param3:Function) : void
      {
         this._binder.bind(param1,param2,param3);
      }
      
      final protected function setOptions(param1:uint, param2:Boolean = true) : void
      {
         this._options = param2 ? uint(this._options | param1) : param1;
      }
      
      final protected function setAnything(param1:Object, ... rest) : void
      {
         var _loc4_:* = undefined;
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(param1 is Function)
         {
            _loc4_ = param1;
            _loc4_(_loc3_);
         }
         else
         {
            _loc4_ = param1["func"];
            _loc4_(_loc3_,param1);
         }
      }
      
      final protected function setAnything1(param1:Function, param2:Array, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         param1.apply(null,[_loc4_].concat(param2));
      }
      
      final protected function setAlpha(param1:Number, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         DisplayObject(_loc3_).alpha = param1;
      }
      
      final protected function setRotation(param1:Number, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         DisplayObject(_loc3_).rotation = param1;
      }
      
      final protected function setText(param1:Object, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         _setResPacker.setText(_loc3_,Translator.translate(String(param1)));
      }
      
      final protected function setTextNT(param1:Object, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         _setResPacker.setText(_loc3_,String(param1));
      }
      
      final protected function setHtmlText(param1:String, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         TextField(_loc3_).htmlText = Translator.translate(param1);
      }
      
      final protected function setHtmlTextNT(param1:String, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         TextField(_loc3_).htmlText = param1;
      }
      
      final protected function setHyperLinkText(param1:String, param2:String, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         TextField(_loc4_).htmlText = "<a href=\"event:" + param1 + "\"><u>" + Translator.translate(param2) + "</u></a>";
      }
      
      final protected function setHyperLinkTextNT(param1:String, param2:String, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         TextField(_loc4_).htmlText = "<a href=\"event:" + param1 + "\"><u>" + param2 + "</u></a>";
      }
      
      final protected function setButtonMode(param1:Boolean, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         Sprite(_loc3_).buttonMode = param1;
      }
      
      final protected function setButtonEnabled(param1:Object, ... rest) : void
      {
         var _loc3_:TipsManager = TipsManager.getInstance();
         var _loc4_:SimpleButton = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         var _loc5_:Boolean = Boolean(param1);
         var _loc6_:Boolean = false;
         var _loc7_:String = null;
         if(!(param1 is Boolean))
         {
            _loc5_ = Boolean(param1["enabled"]);
            _loc6_ = Boolean(param1["notGray"]);
            _loc7_ = param1["disabledTips"];
         }
         _loc3_.removeTips(_loc4_);
         DisplayUtil.clearFilters(_loc4_);
         if(!(_loc4_.enabled = _loc5_))
         {
            if(!_loc6_)
            {
               DisplayUtil.applyGray(_loc4_);
            }
            if(_loc7_ != null)
            {
               _loc3_.addTips(_loc4_,_loc7_);
            }
         }
      }
      
      final protected function setButtonContainerEnabled(param1:Object, ... rest) : void
      {
         var _loc3_:TipsManager = TipsManager.getInstance();
         var _loc4_:DisplayObjectContainer = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         var _loc5_:Boolean = Boolean(param1);
         var _loc6_:Boolean = false;
         var _loc7_:String = null;
         if(!(param1 is Boolean))
         {
            _loc5_ = Boolean(param1["enabled"]);
            _loc6_ = Boolean(param1["notGray"]);
            _loc7_ = param1["disabledTips"];
         }
         _loc3_.removeTips(_loc4_);
         DisplayUtil.clearFilters(_loc4_);
         if(!(_loc4_.mouseChildren = _loc5_))
         {
            if(!_loc6_)
            {
               DisplayUtil.applyGray(_loc4_);
            }
            if(_loc7_ != null)
            {
               _loc3_.addTips(_loc4_,_loc7_);
            }
         }
      }
      
      final protected function setMcDigit(param1:Number, ... rest) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         var _loc4_:int = int(param1);
         if(Sprite(_loc3_).getChildByName("mdr0") != null)
         {
            _loc5_ = 0;
            _loc6_ = 0;
            while(_loc6_ < Sprite(_loc3_).numChildren)
            {
               if(Sprite(_loc3_).getChildByName("mdr" + _loc6_) != null)
               {
                  if(_loc5_ == 0)
                  {
                     _loc5_ = 10;
                  }
                  else
                  {
                     _loc5_ *= 10;
                  }
               }
               _loc6_++;
            }
            McDigitHelper.intToMCAuto(param1 * _loc5_,Sprite(_loc3_),null,"mdr");
         }
         McDigitHelper.intToMCAuto(_loc4_,Sprite(_loc3_));
      }
      
      final protected function setVisible(param1:Boolean, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         DisplayObject(_loc3_).visible = param1;
      }
      
      final protected function setFrame(param1:Object, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         var _loc4_:int = 0;
         if(param1 === "+1" || param1 === "-1")
         {
            _loc4_ = int(param1);
         }
         var _loc5_:int = int(param1);
         if(_loc4_ != 0)
         {
            MovieClip(_loc3_).gotoAndStop(MovieClip(_loc3_).currentFrame + _loc4_);
         }
         else if(_loc5_ > 0)
         {
            MovieClip(_loc3_).gotoAndStop(_loc5_);
         }
         else
         {
            MovieClip(_loc3_).gotoAndStop(param1);
         }
      }
      
      final protected function setPlaying(param1:Boolean, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(param1)
         {
            MovieClip(_loc3_).play();
         }
         else
         {
            MovieClip(_loc3_).stop();
         }
      }
      
      final protected function setLocation(param1:Number, param2:Number, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         DisplayObject(_loc4_).x = param1;
         DisplayObject(_loc4_).y = param2;
      }
      
      final protected function setLocationX(param1:Object, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(param1.hasOwnProperty("x"))
         {
            DisplayObject(_loc3_).x = param1["x"];
         }
         if(param1.hasOwnProperty("y"))
         {
            DisplayObject(_loc3_).y = param1["y"];
         }
      }
      
      final protected function setLocationBy(param1:Object, param2:Object, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(param1.hasOwnProperty("x"))
         {
            if(param2.hasOwnProperty("x"))
            {
               DisplayObject(_loc4_).x = param1["x"] + param2["x"];
            }
            else
            {
               DisplayObject(_loc4_).x = param1["x"];
            }
         }
         if(param1.hasOwnProperty("y"))
         {
            if(param2.hasOwnProperty("y"))
            {
               DisplayObject(_loc4_).y = param1["y"] + param2["y"];
            }
            else
            {
               DisplayObject(_loc4_).y = param1["y"];
            }
         }
      }
      
      final protected function setScale(param1:Number, param2:Number, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         DisplayObject(_loc4_).scaleX = param1;
         DisplayObject(_loc4_).scaleY = param2;
      }
      
      final protected function setScaleX(param1:Object, ... rest) : void
      {
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(param1.hasOwnProperty("scaleX"))
         {
            DisplayObject(_loc3_).scaleX = param1["scaleX"];
         }
         else if(param1.hasOwnProperty("x"))
         {
            DisplayObject(_loc3_).scaleX = param1["x"];
         }
         if(param1.hasOwnProperty("scaleY"))
         {
            DisplayObject(_loc3_).scaleX = param1["scaleY"];
         }
         else if(param1.hasOwnProperty("y"))
         {
            DisplayObject(_loc3_).scaleX = param1["y"];
         }
      }
      
      final protected function setMouseEnabled(param1:Boolean, param2:Boolean, ... rest) : void
      {
         var _loc4_:* = this.findView(rest);
         if(_loc4_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(_loc4_ is DisplayObjectContainer)
         {
            DisplayObjectContainer(_loc4_).mouseChildren = param2;
         }
         InteractiveObject(_loc4_).mouseEnabled = param1;
      }
      
      final protected function setTheChild(param1:Object, ... rest) : void
      {
         var _loc4_:String = null;
         var _loc5_:Sprite = null;
         var _loc6_:DisplayObject = null;
         var _loc7_:DisplayObject = null;
         var _loc3_:* = this.findView(rest);
         if(_loc3_ == null)
         {
            throw new Error(getErrorMessage(rest));
         }
         if(param1 == null)
         {
            DisplayUtil.clearContainer(_loc3_);
         }
         else if(param1 is DisplayObject)
         {
            DisplayUtil.clearContainer(_loc3_);
            DisplayObjectContainer(_loc3_).addChild(DisplayObject(param1));
         }
         else
         {
            _loc4_ = param1["key"];
            if(_loc4_ != null)
            {
               _loc7_ = DisplayObjectContainer(_loc3_).getChildByName(_loc4_);
               if(_loc7_ != null && _loc7_.name == _loc4_)
               {
                  return;
               }
            }
            _loc5_ = new Sprite();
            if(param1["child"] is DisplayObject)
            {
               _loc6_ = param1["child"];
            }
            else
            {
               if(!(param1["child"] is Function))
               {
                  throw new Error("Invalid child type: " + typeof param1["child"]);
               }
               _loc6_ = (param1["child"] as Function)();
            }
            if(_loc4_ != null)
            {
               _loc5_.name = _loc4_;
            }
            _loc5_.addChild(_loc6_);
            DisplayUtil.clearContainer(_loc3_);
            DisplayObjectContainer(_loc3_).addChild(_loc5_);
         }
      }
      
      final protected function setAsBitmap(... rest) : void
      {
         var _loc2_:DisplayObject = this.findView(rest);
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:Bitmap = new Bitmap(new BitmapData(960,560,true,0));
         var _loc4_:Matrix = new Matrix(1,0,0,1,_loc2_.x,_loc2_.y);
         _loc3_.bitmapData.draw(_loc2_,_loc4_);
         _loc3_.name = _loc2_.name;
         _loc2_.parent.addChild(_loc3_);
         _loc2_.parent.swapChildren(_loc2_,_loc3_);
         _loc2_.parent[_loc2_.name] = null;
         _loc2_.parent.removeChild(_loc2_);
      }
      
      final protected function setTipsFromFrameLabel(... rest) : void
      {
         var tipsMgr:TipsManager = null;
         var targetD:DisplayObjectContainer = null;
         var i:int = 0;
         var child:DisplayObject = null;
         var params:Array = rest;
         var doSetTips:Function = function(param1:MovieClip):void
         {
            var _loc2_:Array = null;
            if(param1.currentFrameLabel.indexOf("material") != -1)
            {
               TipsHelper.addMaterialsTips(param1,param1.currentFrameLabel);
            }
            else if(param1.currentFrameLabel.indexOf("complex") != -1)
            {
               _loc2_ = param1.currentFrameLabel.split("_");
               tipsMgr.addComplexTips(param1,_loc2_[1],_loc2_.slice(2).join("_"));
            }
            else
            {
               tipsMgr.addTips(param1,param1.currentFrameLabel);
            }
         };
         tipsMgr = TipsManager.getInstance();
         var target:* = this.findView(params);
         if(target == null)
         {
            throw new Error(getErrorMessage(params));
         }
         if(target is DisplayObjectContainer)
         {
            targetD = target;
            i = 0;
            while(i < targetD.numChildren)
            {
               child = targetD.getChildAt(i);
               if(child != null && child is MovieClip && child.name == "tipsFrameLabel")
               {
                  doSetTips(child as MovieClip);
               }
               i++;
            }
         }
         else if(target is MovieClip)
         {
            doSetTips(target);
         }
      }
      
      protected function lockOperation() : void
      {
         if(this._lock == null)
         {
            this._lock = new Sprite();
            this._lock.graphics.beginFill(0,0);
            this._lock.graphics.drawRect(0,0,960,560);
            this._lock.graphics.endFill();
         }
         addChild(this._lock);
      }
      
      protected function unlockOperation() : void
      {
         if(this._lock != null && this._lock.parent != null)
         {
            this._lock.parent.removeChild(this._lock);
         }
      }
      
      private function findView(param1:Array) : *
      {
         var _loc4_:String = null;
         var _loc2_:DisplayObject = this.getSpecRoot();
         var _loc3_:int = 0;
         if(param1.length == 0)
         {
            return _loc2_;
         }
         if(param1[0] is DisplayObject)
         {
            _loc2_ = param1[0];
            _loc3_ = 1;
         }
         while(_loc3_ < param1.length)
         {
            _loc4_ = String(param1[_loc3_]);
            if(_loc2_[_loc4_] == null)
            {
               _loc2_ = (_loc2_ as DisplayObjectContainer).getChildByName("$wrapTextContainer_" + _loc4_);
               if(_loc2_ != null)
               {
                  _loc2_ = _loc2_[_loc4_];
               }
            }
            else
            {
               _loc2_ = _loc2_[_loc4_];
            }
            if(_loc2_ == null)
            {
               break;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      final protected function findViewCombo(... rest) : *
      {
         if(rest.length == 0)
         {
            return null;
         }
         var _loc2_:DisplayObject = this.getSpecRoot();
         if(rest[0] is DisplayObjectContainer)
         {
            if(rest.length == 1)
            {
               return null;
            }
            _loc2_ = rest[0];
         }
         var _loc3_:int = 0;
         while(_loc3_ < rest.length)
         {
            if(rest[_loc3_] is int)
            {
               if(int(rest[_loc3_]) >= DisplayObjectContainer(_loc2_).numChildren)
               {
                  return null;
               }
               _loc2_ = DisplayObjectContainer(_loc2_).getChildAt(rest[_loc3_]);
            }
            else if(rest[_loc3_] is String)
            {
               _loc2_ = DisplayObjectContainer(_loc2_).getChildByName(rest[_loc3_]);
               if(_loc2_ == null)
               {
                  return null;
               }
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      final protected function findViews(param1:String, param2:int, ... rest) : *
      {
         var _loc4_:* = undefined;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc5_:String = param1.substr(0,3);
         var _loc6_:DisplayObjectContainer = this.findView(rest);
         for(_loc7_ in VIEW_VECTOR_MAP)
         {
            if(_loc5_.indexOf(_loc7_) != -1)
            {
               _loc4_ = new (VIEW_VECTOR_MAP[_loc7_] as Class)(param2);
            }
         }
         _loc8_ = 0;
         while(_loc8_ < _loc4_.length)
         {
            _loc4_[_loc8_] = _loc6_[param1 + _loc8_];
            _loc8_++;
         }
         return _loc4_;
      }
      
      private function onClickJumpUrl(param1:String) : void
      {
         var _loc2_:Array = param1.split("_");
         var _loc3_:TextField = this.getSpecRoot()[param1.split("_")[1]];
         navigateToURL(new URLRequest(_loc3_.text),"_blank");
      }
   }
}

