// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.AlignType;
   import com.fairygui.Controller;
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GMovieClip;
   import com.fairygui.GObject;
   import com.fairygui.GProgressBar;
   import com.fairygui.GRichTextField;
   import com.fairygui.GTextField;
   import flash.geom.Rectangle;
   import flash.utils.clearTimeout;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.common.DisplayUtil;
   import mmo.common.NumberUtil;
   import mmo.common.aoqi.packer.renderobj.SetObjGRender;
   import mmo.common.utils.tips.TipsManager;
   import mmo.common.vsp.FC;
   import mmo.config.ConfigReader;
   
   public class SetGResPacker implements ISetResPacker
   {
      
      private static const OPTIONAL_FLAG:String = SetObjGRender.OPTIONAL_FLAG;
      
      private static const THROW_ERROR_TIME:int = 1000;
      
      private var _res:GComponent;
      
      private var _enabledThrowError:Boolean = false;
      
      private var _enabledSkipSelection:Boolean = true;
      
      private var _setResMark:SetResMark;
      
      private var _setObjRender:SetObjGRender;
      
      private var _errorPreprocessor:Function = null;
      
      public function SetGResPacker(param1:GComponent)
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
         var _loc3_:* = this.getChild(param1);
         if(Boolean(_loc3_))
         {
            if(!(_loc3_ is GTextField))
            {
               this.tryThrowError(param1,"It is not a GTextField. %P");
               return this;
            }
            TxtAutoScrollerProxy.instance.setText(_loc3_,param2 + "");
            this._setResMark.mark(_loc3_);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setVisible(param1:*, param2:Boolean = false) : ISetResPacker
      {
         var _loc3_:* = this.getChild(param1);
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
         var _loc2_:GObject = this.getChild(param1);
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
         if(_loc2_.parent.getChild("__DEBUG_TAG__") != null)
         {
            return this;
         }
         var _loc3_:GObject = new GObject(SetResPackerFactory.createDebugWrapTag(new Rectangle(_loc2_.x,_loc2_.y,_loc2_.width,_loc2_.height)));
         _loc3_.name = "__DEBUG_TAG__";
         _loc3_.touchable = false;
         _loc2_.parent.addChild(_loc3_);
         return this;
      }
      
      public function setFrame(param1:*, param2:Object) : ISetResPacker
      {
         var _loc4_:Controller = null;
         var _loc3_:* = this.getChild(param1);
         if(Boolean(_loc3_))
         {
            if(_loc3_ is GMovieClip)
            {
               if(!(param2 is int))
               {
                  this.tryThrowError(param1,"frame must be int @ %P");
                  return this;
               }
               _loc3_.frame = int(param2) - 1;
            }
            else if(_loc3_ is GComponent)
            {
               _loc4_ = FC(GComponent(_loc3_));
               if(!Boolean(_loc4_))
               {
                  this.tryThrowError(param1,"Controller not found, by vs/mc/fr, @ %P");
                  return this;
               }
               if(param2 is int)
               {
                  _loc4_.selectedIndex = int(param2) - 1;
               }
               else if(param2 is String)
               {
                  _loc4_.selectedPage = param2.toString();
               }
               else
               {
                  this.tryThrowError(param1,"frame must be int|string @ %P");
               }
            }
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : ISetResPacker
      {
         var _loc5_:* = this.getChild(param1);
         if(Boolean(_loc5_))
         {
            if(_loc5_ is GTextField)
            {
               this.setText(_loc5_,param2.toString());
               if(param4)
               {
                  GTextField(_loc5_).align = AlignType.Center;
               }
            }
            else
            {
               NumberUtil.instance.setArtNumSimple(_loc5_,param2,param3,param4);
            }
            this._setResMark.mark(_loc5_);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setArtNumS(param1:*, param2:Number, param3:Boolean = false) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1) as GComponent;
         if(Boolean(_loc4_))
         {
            NumberUtil.instance.setArtNumSimple(_loc4_,param2,param3);
            this._setResMark.mark(_loc4_);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setSize(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(Boolean(_loc4_))
         {
            _loc4_.setSize(param2,param3);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setPos(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(Boolean(_loc4_))
         {
            _loc4_.setXY(param2,param3);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setScale(param1:*, param2:Number, param3:Number) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(Boolean(_loc4_))
         {
            _loc4_.setScale(param2,param3);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setMouseState(param1:*, param2:Boolean = false, param3:Boolean = false) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(Boolean(_loc4_))
         {
            _loc4_.touchable = param2;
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
         var _loc5_:* = this.getChild(param1) as GComponent;
         if(Boolean(_loc5_))
         {
            if(typeof param2 === "number")
            {
               _loc6_ = param2 === 0 ? false : true;
            }
            else if(typeof param2 === "boolean")
            {
               _loc6_ = param2;
            }
            else
            {
               _loc6_ = Boolean(param2["enabled"]);
               if(_loc6_ === undefined)
               {
                  this.tryThrowError(param1,"value is meant to a object:value.enabled can not be undefined!");
                  return this;
               }
               param3 = param2["disabledTips"];
               param4 = Boolean(param2["notGray"]);
            }
            if(_loc5_ is GButton)
            {
               _loc5_.enabled = _loc6_;
               _loc5_.useHandCursor = _loc6_;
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
      
      public function setRotation(param1:*, param2:Number) : ISetResPacker
      {
         var _loc3_:* = this.getChild(param1);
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
         var _loc3_:* = this.getChild(param1);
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
         var _loc4_:* = undefined;
         var _loc3_:* = this.getChild(param1);
         if(Boolean(_loc3_))
         {
            for(_loc4_ in param2)
            {
               if(Boolean(_loc3_.hasOwnProperty(_loc4_)))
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
      
      public function setTips(param1:*, param2:* = null) : ISetResPacker
      {
         var _loc3_:GObject = this.getChild(param1);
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
      
      public function setProgressBar(param1:*, param2:Number, param3:Number = -1) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1) as GProgressBar;
         if(Boolean(_loc4_))
         {
            if(param3 > 0)
            {
               _loc4_.max = param3;
            }
            _loc4_.value = param2;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setUnevenProgressBar(param1:*, param2:int, param3:Array, param4:Array) : ISetResPacker
      {
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc5_:* = this.getChild(param1) as GProgressBar;
         if(Boolean(_loc5_))
         {
            _loc6_ = _loc5_.max;
            _loc7_ = 0;
            while(_loc7_ < param3.length)
            {
               _loc8_ = int(param3[_loc7_]);
               if(param2 < _loc8_)
               {
                  _loc9_ = _loc7_ > 0 ? int(param3[_loc7_ - 1]) : 0;
                  _loc10_ = _loc7_ > 0 ? int(param4[_loc7_ - 1]) : 0;
                  _loc11_ = int(param4[_loc7_]);
                  _loc6_ = (param2 - _loc9_) / (_loc8_ - _loc9_) * (_loc11_ - _loc10_) + _loc10_;
                  break;
               }
               _loc7_++;
            }
            _loc5_.value = _loc6_;
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setAnything(param1:*, param2:*, param3:Array = null) : ISetResPacker
      {
         var params:* = param1;
         var value:* = param2;
         var argArray:Array = param3;
         var target:* = this.getChild(params);
         try
         {
            if(value is Function)
            {
               (value as Function).apply(null,argArray == null ? [target] : [target].concat(argArray));
            }
            else
            {
               (value["func"] as Function)(target,value);
            }
         }
         catch(e:Error)
         {
            throwDelay(e);
         }
         return this;
      }
      
      public function setTheChild(param1:*, param2:*) : ISetResPacker
      {
         var _loc3_:* = undefined;
         var _loc4_:String = null;
         var _loc5_:GComponent = null;
         var _loc6_:GObject = null;
         var _loc7_:* = undefined;
         _loc3_ = this.getChild(param1);
         if(_loc3_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         _loc3_ = _loc3_ as GComponent;
         if(_loc3_ == null)
         {
            this.tryThrowError(param1,"Target is not a GComponent.");
            return this;
         }
         if(param2 == null)
         {
            DisplayUtil.clearContainer(_loc3_);
         }
         else if(param2 is GObject)
         {
            DisplayUtil.clearContainer(_loc3_);
            _loc3_.addChild(param2);
         }
         else
         {
            _loc4_ = param2["key"];
            if(_loc4_ != null)
            {
               _loc7_ = _loc3_.getChild(_loc4_) as GComponent;
               if(_loc7_ != null && _loc7_.name == _loc4_)
               {
                  return this;
               }
            }
            _loc5_ = new GComponent();
            if(param2["child"] is GObject)
            {
               _loc6_ = param2["child"];
            }
            else
            {
               if(!(param2["child"] is Function))
               {
                  this.tryThrowError(param1,"Invalid child type: " + typeof param2["child"]);
                  return this;
               }
               _loc6_ = (param2["child"] as Function)();
            }
            if(_loc4_ != null)
            {
               _loc5_.name = _loc4_;
            }
            _loc5_.addChild(_loc6_);
            DisplayUtil.clearContainer(_loc3_);
            _loc3_.addChild(_loc5_);
         }
         return this;
      }
      
      public function setByObj(param1:Object) : void
      {
         if(this._setObjRender == null)
         {
            this._setObjRender = new SetObjGRender(this);
         }
         this._setObjRender.render(param1);
      }
      
      public function setGTextVar(param1:*, param2:String, param3:String) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(Boolean(_loc4_))
         {
            if(!(_loc4_ is GTextField))
            {
               this.tryThrowError(param1,"It is not a GTextField. %P");
               return this;
            }
            (_loc4_ as GTextField).setVar(param2,param3).flushVars();
            this._setResMark.mark(_loc4_);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      public function setGTextVarByObj(param1:*, param2:Object) : ISetResPacker
      {
         var _loc4_:GTextField = null;
         var _loc5_:String = null;
         var _loc3_:* = this.getChild(param1);
         if(Boolean(_loc3_))
         {
            if(!(_loc3_ is GTextField))
            {
               this.tryThrowError(param1,"It is not a GTextField. %P");
               return this;
            }
            _loc4_ = _loc3_ as GTextField;
            for(_loc5_ in param2)
            {
               _loc4_.setVar(_loc5_,String(param2[_loc5_]));
            }
            _loc4_.flushVars();
            this._setResMark.mark(_loc3_);
         }
         else
         {
            this.tryThrowNotFoundError(param1);
         }
         return this;
      }
      
      private function hasOptionalFlag(param1:*) : Boolean
      {
         if(param1 is String)
         {
            return param1.indexOf(SetGResPacker.OPTIONAL_FLAG) === String(param1).length - 1;
         }
         return false;
      }
      
      public function getChild(param1:*) : *
      {
         var _loc3_:GObject = null;
         var _loc5_:* = undefined;
         var _loc6_:int = 0;
         if(param1 == "" || param1 is Array && param1.length == 0)
         {
            return this._res;
         }
         if(param1 is GObject)
         {
            return param1;
         }
         var _loc2_:GComponent = this._res;
         var _loc4_:* = [];
         if(typeof param1 === "string")
         {
            param1 = String(param1).replace(SetGResPacker.OPTIONAL_FLAG,"");
            _loc4_ = param1.split(".");
         }
         else if(param1 is Array)
         {
            _loc6_ = 0;
            if(param1[0] is GComponent)
            {
               if(param1.length === 1)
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
            _loc3_ = this.findChild(_loc2_,_loc5_);
            if(!_loc3_)
            {
               break;
            }
            _loc2_ = _loc3_ as GComponent;
         }
         return _loc3_;
      }
      
      public function hasChild(param1:*) : Boolean
      {
         return this.getChild(param1) != null;
      }
      
      public function getController(param1:*) : Controller
      {
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc2_:Array = [];
         if(typeof param1 === "string")
         {
            _loc2_ = param1.split(".");
         }
         else if(param1 is Array)
         {
            _loc6_ = 0;
            while(_loc6_ < param1.length)
            {
               _loc2_ = _loc2_.concat(param1[_loc6_].split("."));
               _loc6_++;
            }
         }
         var _loc3_:String = _loc2_.pop();
         var _loc4_:GComponent = this._res;
         for each(_loc5_ in _loc2_)
         {
            _loc4_ = _loc4_.getChild(_loc5_) as GComponent;
         }
         return _loc4_.getController(_loc3_);
      }
      
      public function getParent(param1:*) : GComponent
      {
         var _loc2_:* = this.getChild(param1) as GComponent;
         if(Boolean(_loc2_))
         {
            if(this.enabledSkipSelection && _loc2_.parent.name.indexOf("item") == 0 && Boolean(FC(_loc2_.parent.parent,["df"])))
            {
               return _loc2_.parent.parent;
            }
            return _loc2_.parent as GComponent;
         }
         return null;
      }
      
      public function findChild(param1:GComponent, param2:String) : GObject
      {
         var _loc4_:Controller = null;
         var _loc5_:int = 0;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         if(param1 == null)
         {
            return null;
         }
         var _loc3_:* = param1.getChild(param2);
         if(_loc3_ == null)
         {
            _loc3_ = param1.getChild("$wrapTextContainer_" + param2);
            if(_loc3_ != null)
            {
               _loc3_ = _loc3_.getChild(param2);
            }
         }
         if(!_loc3_ && this.enabledSkipSelection)
         {
            _loc4_ = param1.getController("vs") || param1.getController("mc") || param1.getController("df");
            if(Boolean(_loc4_))
            {
               _loc6_ = param1.getChild("item" + _loc4_.selectedIndex) as GComponent;
               if(Boolean(_loc6_))
               {
                  _loc3_ = this.findChild(_loc6_,param2);
                  if(Boolean(_loc3_))
                  {
                     return _loc3_;
                  }
               }
               else
               {
                  _loc6_ = param1.getChild("item" + _loc4_.selectedIndex + "." + param2);
                  if(Boolean(_loc6_))
                  {
                     return _loc6_;
                  }
               }
            }
            _loc5_ = 0;
            while(true)
            {
               _loc7_ = param1.getChild("block" + _loc5_) as GComponent;
               if(!Boolean(_loc7_))
               {
                  break;
               }
               _loc3_ = this.findChild(_loc7_,param2);
               if(Boolean(_loc3_))
               {
                  return _loc3_;
               }
               _loc5_++;
            }
         }
         return _loc3_;
      }
      
      public function asGRes() : SetGResPacker
      {
         return this;
      }
      
      public function asRes() : SetResPacker
      {
         throw new Error("SetGRes can\'t be SetRes");
      }
      
      public function tryThrowNotFoundError(param1:*) : void
      {
         if(this.hasOptionalFlag(param1))
         {
            return;
         }
         this.tryThrowError(param1,"getChild:%P is null!");
      }
      
      private function getExtraErrorMsg() : String
      {
         return " [@SetResPacker rootCls=\"" + getQualifiedClassName(this._res) + "\"]";
      }
      
      private function tryThrowError(param1:*, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         if(this._enabledThrowError)
         {
            if(param1 is GComponent)
            {
               _loc3_ = param1.name;
            }
            else if(typeof param1 === "string")
            {
               _loc3_ = param1;
            }
            else if(param1 is Array)
            {
               if(param1[0] is GComponent)
               {
                  _loc4_ = [GComponent(param1[0]).name].concat(param1.slice(1));
                  _loc3_ = _loc4_.join(".");
               }
               else
               {
                  _loc3_ = param1.join(".");
               }
            }
            this.throwDelay(new Error(param2.replace("%P",_loc3_) + this.getExtraErrorMsg()));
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
         },SetGResPacker.THROW_ERROR_TIME);
      }
      
      public function setHtmlText(param1:*, param2:String) : ISetResPacker
      {
         return this.setText(param1,param2);
      }
      
      public function setHyperLinkText(param1:*, param2:*, param3:String) : ISetResPacker
      {
         var _loc4_:* = this.getChild(param1);
         if(_loc4_ == null)
         {
            this.tryThrowNotFoundError(param1);
         }
         else if(_loc4_ is GRichTextField)
         {
            return this.setText(param1,"<a href=\"event:" + param3 + "\"><u>" + param2 + "</u></a>");
         }
         return this.setText(param1,param2);
      }
      
      public function setButtonMode(param1:*, param2:Boolean = false) : ISetResPacker
      {
         return this;
      }
      
      public function setAsBitmap(param1:*) : ISetResPacker
      {
         return this;
      }
   }
}

