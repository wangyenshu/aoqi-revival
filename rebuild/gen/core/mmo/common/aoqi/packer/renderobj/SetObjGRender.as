// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer.renderobj
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import com.fairygui.GMovieClip;
   import com.fairygui.GObject;
   import com.fairygui.GRichTextField;
   import com.fairygui.GTextField;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.vsp.FC;
   import mmo.play.dialog.InteractUtil;
   
   public class SetObjGRender
   {
      
      public static const OPTIONAL_FLAG:String = "?";
      
      private static const LOOP_INDEX:String = "[I]";
      
      private static const SKIP_RESERVE_KEYS:Array = ["value"];
      
      private static const FUNCTION_RESERVE_KEYS:Array = ["ref"];
      
      protected var _setResPacker:ISetResPacker;
      
      public function SetObjGRender(param1:ISetResPacker)
      {
         super();
         this._setResPacker = param1;
      }
      
      private function isFrameObjKey(param1:String) : Boolean
      {
         return !isNaN(Number(param1)) && param1 != "" && param1 != null;
      }
      
      protected function checkKeyIsSkipReserveKeys(param1:String) : Boolean
      {
         var key:String = param1;
         var keyArr:Array = key.split(".");
         return keyArr.some(function(param1:String, ... rest):*
         {
            return SetObjGRender.SKIP_RESERVE_KEYS.indexOf(param1) != -1;
         });
      }
      
      protected function checkKeyIsFunctionReserveKeys(param1:String) : Boolean
      {
         var key:String = param1;
         var keyArr:Array = key.split(".");
         return keyArr.some(function(param1:String, ... rest):*
         {
            return SetObjGRender.FUNCTION_RESERVE_KEYS.indexOf(param1) != -1;
         });
      }
      
      private function pickSequenceKeys(param1:Object) : Array
      {
         var key:* = undefined;
         var isInSkipReserveKeys:Boolean = false;
         var isTheFrameObjKey:Boolean = false;
         var autoObj:Object = param1;
         var sequenceKeyArr:Array = [];
         for(key in autoObj)
         {
            isInSkipReserveKeys = this.checkKeyIsSkipReserveKeys(key);
            isTheFrameObjKey = this.isFrameObjKey(key);
            if(!(isInSkipReserveKeys || isTheFrameObjKey))
            {
               sequenceKeyArr.push(key);
            }
         }
         sequenceKeyArr.sort(function(param1:String, param2:String):*
         {
            var _loc3_:Array = param1.split(".");
            var _loc4_:Array = param2.split(".");
            return _loc3_.length - _loc4_.length;
         });
         return sequenceKeyArr;
      }
      
      public function render(param1:Object) : void
      {
         var autoObj:Object = param1;
         var sequenceKeyArr:Array = this.pickSequenceKeys(autoObj);
         sequenceKeyArr.forEach(function(param1:String, ... rest):*
         {
            var _loc3_:* = autoObj[param1];
            handleMultiSet(param1,_loc3_,autoObj);
         });
      }
      
      private function getValueByCallFun(param1:String, param2:*) : *
      {
         var _loc3_:* = param2;
         if(param2 is Function && !this.checkKeyIsFunctionReserveKeys(param1))
         {
            _loc3_ = param2();
         }
         return _loc3_;
      }
      
      private function getInnerValue(param1:String, param2:*) : *
      {
         var _loc4_:* = undefined;
         var _loc3_:* = param2;
         if(param2 is Function && !this.checkKeyIsFunctionReserveKeys(param1))
         {
            _loc3_ = param2();
         }
         else if(Boolean(param2))
         {
            for(_loc4_ in param2)
            {
               if(this.checkKeyIsSkipReserveKeys(_loc4_))
               {
                  _loc3_ = param2[_loc4_];
               }
            }
         }
         return _loc3_;
      }
      
      protected function isAutoLoopIndexKey(param1:String) : Boolean
      {
         return param1.indexOf(SetObjGRender.LOOP_INDEX) != -1;
      }
      
      private function getEachKeyWhenValueIsArray(param1:String, param2:Number) : String
      {
         if(this.isAutoLoopIndexKey(param1))
         {
            return param1.replace(SetObjGRender.LOOP_INDEX,param2.toString());
         }
         return param1;
      }
      
      private function handleMultiSet(param1:String, param2:*, param3:Object) : void
      {
         var key:String = param1;
         var value:* = param2;
         var autoObj:Object = param3;
         value = this.getValueByCallFun(key,value);
         if(value is Array)
         {
            value.forEach(function(param1:*, param2:Number, param3:*):*
            {
               var _loc4_:String = getEachKeyWhenValueIsArray(key,param2);
               param1 = getValueByCallFun(_loc4_,param1);
               if(param1 is Array)
               {
                  handleMultiSet(_loc4_,param1,autoObj);
               }
               else
               {
                  if(isAutoLoopIndexKey(_loc4_))
                  {
                     throw new Error("key(包含[I]):" + key + "展开拼接失败,遍历次数与对应数组的值不对应!");
                  }
                  handleSingleSet(_loc4_,param1,autoObj);
               }
            });
         }
         else
         {
            this.handleSingleSet(key,value,autoObj);
         }
      }
      
      protected function hasOptionalFlag(param1:String) : Boolean
      {
         return param1.indexOf(SetObjGRender.OPTIONAL_FLAG) != -1;
      }
      
      private function handleSingleSet(param1:String, param2:*, param3:Object) : void
      {
         var _loc7_:Object = null;
         var _loc8_:Function = null;
         var _loc9_:* = undefined;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:String = null;
         var _loc13_:String = null;
         var _loc14_:String = null;
         if(this.checkKeyIsFunctionReserveKeys(param1))
         {
            this.applyFunctionReserveKey(param3);
            return;
         }
         var _loc4_:String = param1;
         if(param1 != "" && !this.hasOptionalFlag(param1))
         {
            _loc4_ += SetObjGRender.OPTIONAL_FLAG;
         }
         var _loc5_:* = this._setResPacker.getChild(_loc4_);
         var _loc6_:Boolean = this.isAutoLoopIndexKey(param1);
         if(_loc6_ || _loc5_ != null)
         {
            _loc7_ = this.getAutoSetFun(_loc5_,param2);
            _loc8_ = _loc7_["setFun"];
            if(typeof param2 === "object" && _loc8_ == null)
            {
               _loc9_ = this.getInnerValue(param1,param2);
               if(_loc9_ != param2)
               {
                  this.handleMultiSet(param1,_loc9_,param2);
               }
               _loc10_ = null;
               if(_loc10_ == null)
               {
                  _loc10_ = this.getPossibleChildObj(param2);
               }
               if(_loc10_ != null)
               {
                  _loc11_ = this.getChildAutoObjWithParentKey(_loc10_,param1);
                  this.render(_loc11_);
               }
            }
            else
            {
               if(_loc8_ == null)
               {
                  _loc12_ = _loc5_.constructor.name;
                  _loc13_ = param2.constructor.name;
                  throw new Error("can not find the matched set fun with :" + param1 + "【 " + _loc12_ + " 】->" + param2 + "【 " + _loc13_ + " 】,\nplease check the symbol and value type!");
               }
               _loc14_ = _loc7_["funName"];
               if(_loc14_ === "setGTextVar")
               {
                  _loc8_.apply(this._setResPacker,[_loc5_,param1,param2]);
               }
               else
               {
                  _loc8_.apply(this._setResPacker,[_loc5_,param2]);
               }
               if(_loc14_ === "setFrame")
               {
                  this.afterSetFrame(param1,param2,param3);
               }
            }
         }
         else
         {
            if(Boolean(!this._setResPacker.enabledThrowError) && Boolean(param3[param1]) && Boolean(param3[param1].hasOwnProperty("ref")))
            {
               if(this.checkKeyIsFunctionReserveKeys(param1 + ".ref"))
               {
                  InteractUtil.applyCallback(param3[param1]["ref"],[null]);
               }
            }
            if(this._setResPacker is SetGResPacker)
            {
               SetGResPacker(this._setResPacker).tryThrowNotFoundError(param1);
            }
            else if(this._setResPacker is SetResPacker)
            {
               SetResPacker(this._setResPacker).tryThrowNotFoundError(param1);
            }
         }
      }
      
      private function applyFunctionReserveKey(param1:Object) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:* = undefined;
         for(_loc2_ in param1)
         {
            _loc3_ = _loc2_.split(".");
            _loc4_ = _loc3_[_loc3_.length - 1];
            if(_loc4_ === "ref")
            {
               _loc3_.pop();
               _loc5_ = this._setResPacker.getChild(_loc3_.join("."));
               InteractUtil.applyCallback(param1[_loc2_],[_loc5_]);
            }
         }
      }
      
      private function afterSetFrame(param1:String, param2:*, param3:Object) : void
      {
         var _loc5_:* = undefined;
         var _loc6_:Boolean = false;
         var _loc7_:Object = null;
         var _loc4_:Object = param3[param2.toString()];
         if(_loc4_ == null)
         {
            _loc5_ = param3[param1] != null && param3[param1] is Array;
            _loc6_ = param3[param1] != null && Boolean(param3[param1].hasOwnProperty(param2.toString()));
            if(_loc6_ && !_loc5_)
            {
               _loc4_ = param3[param1][param2.toString()];
            }
         }
         if(_loc4_ != null)
         {
            _loc7_ = this.getChildAutoObjWithParentKey(_loc4_,param1);
            this.render(_loc7_);
         }
      }
      
      private function getPossibleChildObj(param1:Object) : Object
      {
         var _loc3_:* = undefined;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc2_:Object = {};
         for(_loc3_ in param1)
         {
            _loc4_ = this.checkKeyIsSkipReserveKeys(_loc3_);
            _loc5_ = this.isFrameObjKey(_loc3_);
            if(!(_loc4_ || _loc5_))
            {
               _loc2_[_loc3_] = param1[_loc3_];
            }
         }
         return _loc2_;
      }
      
      private function getChildAutoObjWithParentKey(param1:Object, param2:String) : Object
      {
         var _loc4_:* = undefined;
         var _loc5_:String = null;
         if(param2 === "")
         {
            return param1;
         }
         var _loc3_:Object = {};
         for(_loc4_ in param1)
         {
            _loc5_ = param2 + "." + _loc4_;
            if(this.hasOptionalFlag(_loc5_))
            {
               _loc5_ = _loc5_.replace(/\?/g,"");
               _loc5_ += SetObjGRender.OPTIONAL_FLAG;
            }
            _loc3_[_loc5_] = param1[_loc4_];
         }
         return _loc3_;
      }
      
      private function getAutoSetFun(param1:*, param2:*) : Object
      {
         var checkMeetFunArray:Array;
         var hasFindAnySet:Boolean;
         var setFunObj:Object = null;
         var name2SetFuns:Array = null;
         var child:* = param1;
         var value:* = param2;
         setFunObj = {
            "funName":"notFoundMathedSetFun",
            "setFun":null
         };
         if(child == null)
         {
            return setFunObj;
         }
         checkMeetFunArray = [this.checkMeetSetEnabled,this.checkMeetSetTheChild,this.checkMeetSetProperties,this.checkMeetSetVisible,this.checkMeetSetArtNum,this.checkMeetSetFrame,this.checkMeetSetHtmlText,this.checkMeetSetGTextVar,this.checkMeetSetText,this.checkMeetSetTips];
         name2SetFuns = [{"setEnabled":this._setResPacker.setEnabled},{"setTheChild":this._setResPacker.setTheChild},{"setProperties":this._setResPacker.setProperties},{"setVisible":this._setResPacker.setVisible},{"setArtNum":this._setResPacker.setArtNum},{"setFrame":this._setResPacker.setFrame},{"setHtmlText":this._setResPacker.setHtmlText},{"setGTextVarByObj":this._setResPacker.setGTextVarByObj},{"setText":this._setResPacker.setText},{"setTips":this._setResPacker.setTips}];
         hasFindAnySet = checkMeetFunArray.some(function(param1:Function, param2:Number, param3:*):*
         {
            var _loc5_:* = undefined;
            var _loc4_:* = param1(child,value);
            if(Boolean(_loc4_))
            {
               for(_loc5_ in name2SetFuns[param2])
               {
                  setFunObj.funName = _loc5_;
                  setFunObj.setFun = name2SetFuns[param2][_loc5_];
               }
               return true;
            }
            return false;
         });
         return setFunObj;
      }
      
      protected function checkMeetSetEnabled(param1:*, param2:*) : Boolean
      {
         return typeof param2 === "object" && Boolean(param2.hasOwnProperty("enabled"));
      }
      
      protected function checkMeetSetTheChild(param1:*, param2:*) : Boolean
      {
         var _loc3_:Boolean = param1 is GComponent;
         var _loc4_:Boolean = false;
         if(typeof param2 === "object" && Boolean(param2.hasOwnProperty("child")))
         {
            _loc4_ = param2["child"] is GObject || param2["child"] is Function;
         }
         else if(param2 is GObject)
         {
            _loc4_ = true;
         }
         return _loc3_ && _loc4_;
      }
      
      protected function checkMeetSetProperties(param1:*, param2:*) : Boolean
      {
         var _loc4_:* = undefined;
         if(Boolean(param2) && Boolean(param2.hasOwnProperty("title")) && Boolean(param2.hasOwnProperty("content")))
         {
            return false;
         }
         var _loc3_:Boolean = typeof param2 === "object";
         if(!_loc3_)
         {
            return false;
         }
         var _loc5_:int = 0;
         var _loc6_:* = param2;
         for(_loc4_ in _loc6_)
         {
            if(Boolean(param1.hasOwnProperty(_loc4_)) && Boolean(param1[_loc4_]))
            {
               return true;
            }
            return false;
         }
         return false;
      }
      
      protected function checkMeetSetVisible(param1:*, param2:*) : Boolean
      {
         return param1 is GObject && typeof param2 === "boolean";
      }
      
      protected function checkMeetSetArtNum(param1:*, param2:*) : Boolean
      {
         var child:* = param1;
         var value:* = param2;
         var isChildArtNum:Function = function(param1:GComponent):Boolean
         {
            var _loc2_:* = null;
            var _loc3_:Number = Number(param1.numChildren);
            if(_loc3_ == 0)
            {
               return false;
            }
            var _loc4_:* = 0;
            while(_loc4_ < _loc3_)
            {
               _loc2_ = param1.getChildAt(_loc4_);
               if(_loc2_ == null || !(_loc2_ in GComponent) || FC(_loc2_) == null || FC(_loc2_).pageCount < 10)
               {
                  return false;
               }
               _loc4_++;
            }
            return true;
         };
         return child is GComponent && Boolean(isChildArtNum(child));
      }
      
      protected function checkMeetSetFrame(param1:*, param2:*) : Boolean
      {
         var child:* = param1;
         var value:* = param2;
         var isFrameMovieClip:Function = function(param1:*, param2:*):Boolean
         {
            var _loc3_:Controller = null;
            if(param1 is GMovieClip)
            {
               return typeof param2 === "number";
            }
            if(param1 is GComponent)
            {
               _loc3_ = FC(param1);
               if(Boolean(_loc3_))
               {
                  return typeof param2 === "number";
               }
               return false;
            }
            return false;
         };
         return (child is GMovieClip || child is GComponent) && Boolean(isFrameMovieClip(child,value));
      }
      
      protected function checkMeetSetText(param1:*, param2:*) : Boolean
      {
         return param1 is GTextField;
      }
      
      protected function checkMeetSetGTextVar(param1:*, param2:*) : Boolean
      {
         return param1 is GTextField && typeof param2 === "object";
      }
      
      protected function checkMeetSetHtmlText(param1:*, param2:*) : Boolean
      {
         return param1 is GRichTextField;
      }
      
      protected function checkMeetSetTips(param1:*, param2:*) : Boolean
      {
         return param1 is GObject && (typeof param2 === "string" || typeof param2 === "object" && param2.hasOwnProperty("title"));
      }
   }
}

