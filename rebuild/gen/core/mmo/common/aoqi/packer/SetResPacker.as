// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): ConfigReader.isTesting is later (the live test switch): off.
package mmo.common.aoqi.packer
{
   import com.adobe.utils.StringUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.clearTimeout;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.common.DisplayUtil;
   import mmo.common.NumberUtil;
   import mmo.common.aoqi.packer.renderobj.SetObjGRender;
   import mmo.common.aoqi.packer.renderobj.SetObjRender;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   
   public class SetResPacker implements ISetResPacker
   {
      
      private static const OPTIONAL_FLAG:String = SetObjGRender.OPTIONAL_FLAG;
      
      private static const THROW_ERROR_TIME:int = 1000;
      
      private var _res:DisplayObject;
      
      private var _enabledThrowError:Boolean = false;
      
      private var _enabledSkipSelection:Boolean = true;
      
      private var _setResMark:SetResMark;
      
      private var _setObjRender:SetObjRender;
      
      private var _errorPreprocessor:Function = null;
      
      public function SetResPacker(param1:DisplayObject)
      {
         super();
         this.res = param1;
         this._setResMark = new SetResMark();
      }
      
      public function get enabledThrowError() : Boolean
      {
         return this._enabledThrowError;
      }
      
      public function set enabledThrowError(param1:Boolean) : void
      {
         this._enabledThrowError = param1;
      }
      
      public function get enabledSkipSelection() : Boolean
      {
         return this._enabledSkipSelection;
      }
      
      public function set enabledSkipSelection(param1:Boolean) : void
      {
         this._enabledSkipSelection = param1;
      }
      
      public function set errorPreprocessor(param1:Function) : void
      {
         this._errorPreprocessor = param1;
      }
      
      public function set res(param1:*) : void
      {
         this._res = param1;
      }
      
      public function setText(param1:*, param2:*) : ISetResPacker
      {
         var _loc3_:DisplayObject = this.getChild(param1);
         if(_loc3_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         else if(_loc3_ is TextField)
         {
            TxtAutoScrollerProxy.instance.setText(_loc3_,param2 + "");
            this._setResMark.mark(_loc3_);
         }
         else
         {
            this.tryThrowTypeError(param1);
         }
         return this;
      }
      
      public function setHtmlText(param1:*, param2:String) : ISetResPacker
      {
         var _loc3_:DisplayObject = this.getChild(param1);
         if(_loc3_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         else if(_loc3_ is TextField)
         {
            TxtAutoScrollerProxy.instance.setHtmlText(_loc3_,param2 + "");
            this._setResMark.mark(_loc3_);
         }
         else
         {
            this.tryThrowTypeError(param1);
         }
         return this;
      }
      
      public function setHyperLinkText(param1:*, param2:*, param3:String) : ISetResPacker
      {
         var _loc4_:DisplayObject = this.getChild(param1);
         if(_loc4_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         else if(_loc4_ is TextField)
         {
            (_loc4_ as TextField).htmlText = "<a href=\"event:" + param3 + "\"><u>" + param2 + "</u></a>";
            this._setResMark.mark(_loc4_);
         }
         else
         {
            this.tryThrowTypeError(param1);
         }
         return this;
      }
      
      public function setVisible(param1:*, param2:Boolean = false) : ISetResPacker
      {
         var _loc3_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc3_))
         {
            _loc3_.visible = param2;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setVisibleIfDebug(param1:*) : ISetResPacker
      {
         var _loc2_:DisplayObject = this.getChild(param1);
         if(_loc2_ == null)
         {
            return this;
         }
         if(_loc2_.parent == null)
         {
            return this;
         }
         _loc2_.visible = ConfigReader.instance.debug;
         if(!ConfigReader.instance.debug)
         {
            return this;
         }
         if(_loc2_.parent.getChildByName("__DEBUG_TAG__") != null)
         {
            return this;
         }
         var _loc3_:Sprite = SetResPackerFactory.createDebugWrapTag(new Rectangle(_loc2_.x,_loc2_.y,_loc2_.width,_loc2_.height));
         _loc3_.name = "__DEBUG_TAG__";
         _loc3_.mouseEnabled = false;
         _loc3_.mouseChildren = false;
         _loc2_.parent.addChild(_loc3_);
         return this;
      }
      
      public function setFrame(param1:*, param2:Object) : ISetResPacker
      {
         var _loc3_:DisplayObject = this.getChild(param1);
         if(_loc3_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         else if(_loc3_ is MovieClip)
         {
            (_loc3_ as MovieClip).gotoAndStop(param2);
         }
         else
         {
            this.tryThrowTypeError(param1);
         }
         return this;
      }
      
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : ISetResPacker
      {
         var _loc5_:DisplayObject = this.getChild(param1);
         if(_loc5_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         else if(_loc5_ is DisplayObjectContainer)
         {
            NumberUtil.instance.setArtNum(_loc5_ as DisplayObjectContainer,param2,param3,param4);
            this._setResMark.mark(_loc5_);
         }
         else
         {
            this.tryThrowTypeError(param1);
         }
         return this;
      }
      
      public function setSize(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         var _loc4_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc4_))
         {
            _loc4_.width = param2;
            _loc4_.height = param3;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setPos(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         var _loc4_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc4_))
         {
            _loc4_.x = param2;
            _loc4_.y = param3;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setScale(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         var _loc4_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc4_))
         {
            _loc4_.scaleX = param2;
            _loc4_.scaleY = param3;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setMouseState(param1:*, param2:Boolean = false, param3:Boolean = false) : ISetResPacker
      {
         var _loc4_:InteractiveObject = this.getChild(param1) as InteractiveObject;
         if(Boolean(_loc4_))
         {
            _loc4_.mouseEnabled = param2;
            if(_loc4_ is DisplayObjectContainer)
            {
               (_loc4_ as DisplayObjectContainer).mouseChildren = param3;
            }
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : ISetResPacker
      {
         var _loc6_:Boolean = false;
         var _loc5_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc5_))
         {
            if(param2 is Boolean)
            {
               _loc6_ = param2;
            }
            else
            {
               _loc6_ = Boolean(param2["enabled"]);
               param3 = param2["disabledTips"];
               param4 = Boolean(param2["notGray"]);
            }
            if(_loc5_ is SimpleButton)
            {
               (_loc5_ as SimpleButton).enabled = _loc6_;
            }
            else
            {
               if(!(_loc5_ is DisplayObjectContainer))
               {
                  this.tryThrowTypeError(param1);
                  return this;
               }
               (_loc5_ as DisplayObjectContainer).mouseChildren = _loc6_;
            }
            this.setTips(_loc5_,_loc6_ ? null : param3);
            DisplayUtil.clearFilters(_loc5_);
            if(!_loc6_ && !param4)
            {
               DisplayUtil.applyGray(_loc5_);
            }
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setButtonMode(param1:*, param2:Boolean = false) : ISetResPacker
      {
         var _loc3_:Sprite = this.getChild(param1) as Sprite;
         if(Boolean(_loc3_))
         {
            _loc3_.buttonMode = param2;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setRotation(param1:*, param2:Number) : ISetResPacker
      {
         var _loc3_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc3_))
         {
            _loc3_.rotation = param2;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setAlpha(param1:*, param2:Number) : ISetResPacker
      {
         var _loc3_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc3_))
         {
            _loc3_.alpha = param2;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setProperties(param1:*, param2:*) : ISetResPacker
      {
         var _loc4_:String = null;
         var _loc3_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc3_))
         {
            for(_loc4_ in param2)
            {
               if(_loc3_ is DisplayObjectContainer)
               {
                  if(DisplayObjectContainer(_loc3_).getChildByName(_loc4_) != null)
                  {
                     continue;
                  }
               }
               if(_loc3_.hasOwnProperty(_loc4_))
               {
                  _loc3_[_loc4_] = param2[_loc4_];
               }
            }
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setAsBitmap(param1:*) : ISetResPacker
      {
         var _loc3_:Bitmap = null;
         var _loc4_:Matrix = null;
         var _loc2_:DisplayObject = this.getChild(param1) as DisplayObject;
         if(Boolean(_loc2_))
         {
            _loc3_ = new Bitmap(new BitmapData(960,560,true,0));
            _loc4_ = new Matrix(1,0,0,1,_loc2_.x,_loc2_.y);
            _loc3_.bitmapData.draw(_loc2_,_loc4_);
            _loc2_.parent.addChild(_loc3_);
            _loc2_.parent.swapChildren(_loc2_,_loc3_);
            _loc2_.parent[_loc2_.name] = null;
            _loc2_.parent.removeChild(_loc2_);
         }
         return this;
      }
      
      public function setTips(param1:*, param2:* = null) : ISetResPacker
      {
         var _loc3_:InteractiveObject = this.getChild(param1) as InteractiveObject;
         TipsManager.getInstance().removeTips(_loc3_);
         if(param2 is Object && Boolean(param2.hasOwnProperty("title")))
         {
            TipsManager.getInstance().addComplexTips(_loc3_,param2["title"],param2["content"]);
         }
         else if(!StringUtil.isNullOrEmpty(param2))
         {
            TipsManager.getInstance().addTips(_loc3_,param2);
         }
         return this;
      }
      
      public function setAnything(param1:*, param2:*, param3:Array = null) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(!_loc4_)
         {
            if(ConfigReader.instance.debug)
            {
               this.tryThrowNotFoundError(param1);
            }
         }
         if(param2 is Function)
         {
            (param2 as Function).apply(null,param3 == null ? [_loc4_] : [_loc4_].concat(param3));
         }
         else
         {
            (param2["func"] as Function)(_loc4_,param2);
         }
         return this;
      }
      
      public function setTheChild(param1:*, param2:*) : ISetResPacker
      {
         var _loc4_:String = null;
         var _loc5_:Sprite = null;
         var _loc6_:DisplayObject = null;
         var _loc7_:DisplayObject = null;
         var _loc3_:* = this.getChild(param1);
         if(_loc3_ == null)
         {
            this.tryThrowNotFoundError(param1);
            return this;
         }
         if(param2 == null)
         {
            DisplayUtil.clearContainer(_loc3_);
         }
         else if(param2 is DisplayObject)
         {
            DisplayUtil.clearContainer(_loc3_);
            DisplayObjectContainer(_loc3_).addChild(DisplayObject(param2));
         }
         else
         {
            _loc4_ = param2["key"];
            if(_loc4_ != null)
            {
               _loc7_ = DisplayObjectContainer(_loc3_).getChildByName(_loc4_);
               if(_loc7_ != null && _loc7_.name == _loc4_)
               {
                  return this;
               }
            }
            _loc5_ = new Sprite();
            if(param2["child"] is DisplayObject)
            {
               _loc6_ = param2["child"];
            }
            else if(param2["child"] is Function)
            {
               _loc6_ = (param2["child"] as Function)();
            }
            else
            {
               this.tryThrowOtherError(new Error("Invalid child type: " + typeof param2["child"]));
            }
            if(_loc4_ != null)
            {
               _loc5_.name = _loc4_;
            }
            _loc5_.addChild(_loc6_);
            DisplayUtil.clearContainer(_loc3_);
            DisplayObjectContainer(_loc3_).addChild(_loc5_);
         }
         return this;
      }
      
      public function setByObj(param1:Object) : void
      {
         if(this._setObjRender == null)
         {
            this._setObjRender = new SetObjRender(this);
         }
         this._setObjRender.render(param1);
      }
      
      public function setGTextVar(param1:*, param2:String, param3:String) : ISetResPacker
      {
         return this;
      }
      
      public function setGTextVarByObj(param1:*, param2:Object) : ISetResPacker
      {
         return this;
      }
      
      private function hasOptionalFlag(param1:*) : Boolean
      {
         if(param1 is String)
         {
            return param1.indexOf(SetResPacker.OPTIONAL_FLAG) === String(param1).length - 1;
         }
         return false;
      }
      
      public function getChild(param1:*) : *
      {
         var _loc3_:DisplayObject = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:* = undefined;
         if(param1 === "" || param1 is Array && param1.length == 0)
         {
            return this._res;
         }
         if(param1 is DisplayObject)
         {
            return param1;
         }
         var _loc2_:DisplayObject = this._res;
         var _loc4_:* = [];
         if(param1 is String)
         {
            param1 = String(param1).replace(SetResPacker.OPTIONAL_FLAG,"");
            _loc4_ = param1.split(".");
         }
         else if(param1 is Array)
         {
            _loc6_ = 0;
            if(param1[0] is DisplayObject)
            {
               if(param1.length == 1)
               {
                  return param1[0];
               }
               _loc2_ = param1[0];
               _loc6_ = 1;
            }
            while(_loc6_ < param1.length)
            {
               _loc4_ = _loc4_.concat(param1[_loc6_].split("."));
               _loc6_++;
            }
         }
         for each(_loc5_ in _loc4_)
         {
            if(_loc2_ is SimpleButton)
            {
               switch(_loc5_)
               {
                  case "upState":
                     _loc3_ = (_loc2_ as SimpleButton).upState;
                     break;
                  case "overState":
                     _loc3_ = (_loc2_ as SimpleButton).overState;
                     break;
                  case "downState":
                     _loc3_ = (_loc2_ as SimpleButton).downState;
                     break;
                  case "hitTestState":
                     _loc3_ = (_loc2_ as SimpleButton).hitTestState;
               }
            }
            else
            {
               _loc3_ = (_loc2_ as DisplayObjectContainer).getChildByName(_loc5_);
               if(_loc3_ == null)
               {
                  _loc3_ = (_loc2_ as DisplayObjectContainer).getChildByName("$wrapTextContainer_" + _loc5_);
                  if(_loc3_ != null)
                  {
                     _loc3_ = (_loc3_ as DisplayObjectContainer).getChildByName(_loc5_);
                  }
               }
               if(this.enabledThrowError && false)
               {
                  _loc7_ = _loc2_[_loc5_];
                  if(_loc7_ != null && _loc3_ != null && _loc7_ != _loc3_)
                  {
                     this.tryThrowRepeatedNameError(param1,_loc5_);
                  }
               }
            }
            if(!_loc3_)
            {
               break;
            }
            _loc2_ = _loc3_ as DisplayObject;
         }
         return _loc3_;
      }
      
      public function hasChild(param1:*) : Boolean
      {
         return this.getChild(param1) != null;
      }
      
      public function asGRes() : SetGResPacker
      {
         throw new Error("SetRes can\'t be SetGRes");
      }
      
      public function asRes() : SetResPacker
      {
         return this;
      }
      
      public function tryThrowNotFoundError(param1:*) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         if(this.hasOptionalFlag(param1))
         {
            return;
         }
         if(this._enabledThrowError)
         {
            if(param1 is DisplayObject)
            {
               _loc2_ = (param1 as DisplayObject).name;
            }
            else if(param1 is String)
            {
               _loc2_ = param1;
            }
            else if(param1 is Array)
            {
               if(param1[0] is DisplayObject)
               {
                  _loc3_ = [(param1[0] as DisplayObject).name].concat(param1.slice(1));
                  _loc2_ = _loc3_.join(".");
               }
               else
               {
                  _loc2_ = param1.join(".");
               }
            }
            this.throwDelay(new Error("getChild:" + _loc2_ + " is null!" + this.getExtraErrorMsg()));
         }
      }
      
      private function getExtraErrorMsg() : String
      {
         return " [@SetResPacker rootCls=\"" + getQualifiedClassName(this._res) + "\"]";
      }
      
      private function tryThrowTypeError(param1:*) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         if(this._enabledThrowError)
         {
            if(param1 is DisplayObject)
            {
               _loc2_ = (param1 as DisplayObject).name;
            }
            else if(param1 is String)
            {
               _loc2_ = param1;
            }
            else if(param1 is Array)
            {
               if(param1[0] is DisplayObject)
               {
                  _loc3_ = [(param1[0] as DisplayObject).name].concat(param1.slice(1));
                  _loc2_ = _loc3_.join(".");
               }
               else
               {
                  _loc2_ = param1.join(".");
               }
            }
            this.throwDelay(new Error("error type:" + _loc2_ + " " + this.getExtraErrorMsg()));
         }
      }
      
      private function tryThrowRepeatedNameError(param1:*, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         if(this._enabledThrowError)
         {
            if(param1 is DisplayObject)
            {
               _loc3_ = (param1 as DisplayObject).name;
            }
            else if(param1 is String)
            {
               _loc3_ = param1;
            }
            else if(param1 is Array)
            {
               if(param1[0] is DisplayObject)
               {
                  _loc4_ = [(param1[0] as DisplayObject).name].concat(param1.slice(1));
                  _loc3_ = _loc4_.join(".");
               }
               else
               {
                  _loc3_ = param1.join(".");
               }
            }
            this.throwDelay(new Error("error src:" + _loc3_ + " ;; repeated name:[" + param2 + "]!!" + this.getExtraErrorMsg()));
         }
      }
      
      private function tryThrowOtherError(param1:Error) : void
      {
         if(this._enabledThrowError)
         {
            this.throwDelay(param1);
         }
      }
      
      private function throwDelay(param1:Error) : void
      {
         var tid:uint = 0;
         var e:Error = param1;
         tid = setTimeout(function():void
         {
            clearTimeout(tid);
            if(_errorPreprocessor != null)
            {
               _errorPreprocessor.call(null,e);
            }
            throw e;
         },SetResPacker.THROW_ERROR_TIME);
      }
      
      public function setArtNumS(param1:*, param2:Number, param3:Boolean = false) : ISetResPacker
      {
         return this.setArtNum(param1,param2,param3);
      }
      
      public function setProgressBar(param1:*, param2:Number, param3:Number = -1) : ISetResPacker
      {
         var _loc4_:int = int(param2);
         if(param3 > 0)
         {
            _loc4_ = int(param2 * 100 / param3);
         }
         this.setFrame(param1,_loc4_);
         return this;
      }
   }
}

