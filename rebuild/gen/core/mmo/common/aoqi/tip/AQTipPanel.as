// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.tip
{
   import flash.display.DisplayObject;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.dialog.common.strategy.ConsumeStrategy;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.play.dialog.InteractUtil;
   
   public class AQTipPanel extends AQPanel
   {
      
      private static const CONSUME_KEYS:Array = ["gold","diamond","cost"];
      
      private var _enum:AQTipEnum;
      
      public function AQTipPanel(param1:*, param2:String = "", param3:Boolean = false, param4:AQTipEnum = null)
      {
         super(param1,param2,param3);
         if(param4 == null)
         {
            this._enum = AQTipEnum.enum(1);
         }
         else
         {
            this._enum = param4;
         }
      }
      
      private function get keyPrefix2SetFuns() : Object
      {
         return {
            "txt":setText,
            "art":setArtNum,
            "mc":setFrame,
            "sv":setVisible,
            "stc":setTheChild
         };
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         setFrame(res,this._enum.frame);
         var _loc1_:Object = this._enum.params;
         if(_loc1_ != null)
         {
            this.traverse2Set(_loc1_);
            this.doConsumeLogic(_loc1_);
         }
         this.initSpecFrme(this._enum.frame);
      }
      
      protected function initSpecFrme(param1:int) : void
      {
      }
      
      private function getSetFun(param1:String) : Function
      {
         var _loc4_:String = null;
         var _loc2_:Array = param1.split(".");
         var _loc3_:String = _loc2_[_loc2_.length - 1];
         for(_loc4_ in this.keyPrefix2SetFuns)
         {
            if(_loc3_.indexOf(_loc4_) == 0)
            {
               return this.keyPrefix2SetFuns[_loc4_];
            }
         }
         return null;
      }
      
      private function traverse2Set(param1:Object) : void
      {
         var key:String = null;
         var i:int = 0;
         var findSetFun:Function = null;
         var value:* = undefined;
         var params:Object = param1;
         var sortKeyArr:Array = [];
         for(key in params)
         {
            sortKeyArr.push(key);
         }
         sortKeyArr.sort(function(param1:String, param2:String):*
         {
            var _loc3_:Array = param1.split(".");
            var _loc4_:Array = param2.split(".");
            return _loc3_.length - _loc4_.length;
         });
         i = 0;
         while(i < sortKeyArr.length)
         {
            key = sortKeyArr[i];
            if(!(this.checkIsBtnDriveKey(key) || CONSUME_KEYS.indexOf(key) != -1))
            {
               findSetFun = this.getSetFun(key);
               if(findSetFun != null)
               {
                  value = params[key];
                  if(value is Function)
                  {
                     findSetFun(key,value());
                  }
                  else if(value is Array)
                  {
                     value.forEach(function(param1:*, param2:int, param3:*):*
                     {
                        if(param1 is Function)
                        {
                           findSetFun(key + param2,param1());
                        }
                        else
                        {
                           findSetFun(key + param2,param1);
                        }
                     });
                  }
                  else
                  {
                     findSetFun(key,value);
                  }
               }
            }
            i++;
         }
      }
      
      private function doConsumeLogic(param1:Object) : void
      {
         var useItemPush:Boolean = false;
         var params:Object = param1;
         useItemPush = params["useItemPush"] === true;
         CONSUME_KEYS.forEach(function(param1:String, param2:int, param3:Array):*
         {
            var _loc4_:* = undefined;
            var _loc5_:ConsumeStrategy = null;
            if(params[param1] != null)
            {
               _loc4_ = params[param1];
               if(_loc4_ is String && String(_loc4_).match(/8:[1-2]{1}:[0-9]+/) != null)
               {
                  _loc5_ = new ConsumeStrategy(new MaterialCommonData(_loc4_),onWrapConsumeConfirm,false,useItemPush);
               }
               else if(_loc4_ is MaterialCommonData && _loc4_.type == MaterialTypes.MONEY)
               {
                  _loc5_ = new ConsumeStrategy(_loc4_,onWrapConsumeConfirm,false,useItemPush);
               }
               else
               {
                  _loc5_ = new ConsumeStrategy(new MaterialCommonData(MaterialTypes.MONEY,param2 + 1,_loc4_),onWrapConsumeConfirm,false,useItemPush);
               }
               addStrategy(_loc5_);
            }
         });
      }
      
      private function onWrapConsumeConfirm() : void
      {
         this.onConfirm(this._enum.frame);
      }
      
      override protected function setComponents(param1:uint = 0) : void
      {
         super.setComponents(OPT_SET_CHALLENGE_INTERFACE | OPT_SET_MATERIAL_TIPS | param1);
      }
      
      private function checkContainsConsumeLogin() : Boolean
      {
         var params:Object = null;
         params = this._enum.params;
         if(params == null)
         {
            return false;
         }
         return CONSUME_KEYS.some(function(param1:String, param2:int, param3:Array):*
         {
            return params[param1] != null;
         });
      }
      
      private function checkIsBtnDriveKey(param1:String) : Boolean
      {
         var _loc2_:Array = param1.split(".");
         var _loc3_:String = _loc2_[_loc2_.length - 1];
         if(_loc3_.match(/^~[NIT_]*~btn/i) != null || _loc3_.match(/^btn/i) != null)
         {
            return true;
         }
         return false;
      }
      
      override protected function addClickFuncs(param1:uint = 4294967295) : void
      {
         var params:Object;
         var clickMap:Object;
         var key:String = null;
         var options:uint = param1;
         super.addClickFuncs(options);
         params = this._enum.params;
         clickMap = {};
         if(params != null)
         {
            for(key in params)
            {
               if(this.checkIsBtnDriveKey(key))
               {
                  clickMap[key] = params[key];
               }
            }
         }
         if(!this.checkContainsConsumeLogin())
         {
            clickMap["btnConfirm"] = function(param1:Function):*
            {
               onConfirm(_enum.frame);
            };
         }
         clickMap["btnCancel"] = function(param1:Function):*
         {
            applyCallback(_enum.cancelCallback,[]);
         };
         this.initTipClickMap(this._enum.frame,clickMap);
         this.parseBtnDriveLogin(clickMap);
      }
      
      protected function onConfirm(param1:int) : void
      {
         this.applyCallback(this._enum.confirmCallback,[]);
      }
      
      protected function initTipClickMap(param1:int, param2:Object) : void
      {
      }
      
      private function parseBtnDriveLogin(param1:Object) : void
      {
         var name:String = null;
         var callback:Function = null;
         var targetName:String = null;
         var flag:String = null;
         var index:int = 0;
         var clickMap:Object = param1;
         for(name in clickMap)
         {
            callback = clickMap[name];
            targetName = name;
            if(callback != null)
            {
               flag = null;
               if(name.length > 0 && name.charAt(0) == "~")
               {
                  index = name.indexOf("~",1);
                  if(index != -1)
                  {
                     flag = name.substring(1,index);
                     targetName = name.substring(index + 1);
                  }
               }
               if(flag != null)
               {
                  this.regClickFuncByFlag(flag,targetName,callback);
               }
               else if(this.checkIsSpecialRegExpForm(targetName))
               {
                  this._clickHelper.regRegexFunc(targetName,function(param1:String, param2:Function):*
                  {
                     applyCallback(param2,[param1]);
                  },null,[callback]);
               }
               else
               {
                  this._clickHelper.regClickFunc(targetName,function(param1:Function):*
                  {
                     applyCallback(param1,[]);
                  },null,[callback]);
               }
            }
         }
      }
      
      private function checkIsSpecialRegExpForm(param1:String) : Boolean
      {
         return param1.match(/[^A-Za-z0-9_]/) != null;
      }
      
      private function regClickFuncByFlag(param1:String, param2:String, param3:Function) : void
      {
         var flag:String = param1;
         var targetName:String = param2;
         var callback:Function = param3;
         if(flag.match(/[NIT_]+/) == null)
         {
            throw new Error("Not support flag \"" + flag + "\"");
         }
         if(flag == "_")
         {
            this._clickHelper.regClickFunc(targetName,function(param1:Function):*
            {
               applyCallback(param1,[]);
            },null,[callback]);
            return;
         }
         this._clickHelper.regRegexFuncWithTarget(targetName,function(param1:DisplayObject, param2:Function):*
         {
            var _loc3_:Array = [];
            var _loc4_:int = 0;
            while(_loc4_ < flag.length)
            {
               switch(flag.charAt(_loc4_))
               {
                  case "_":
                     break;
                  case "I":
                     _loc3_.push(param1.name.split("_")[1]);
                     break;
                  case "N":
                     _loc3_.push(param1.name);
                     break;
                  case "T":
                     _loc3_.push(param1);
               }
               param1 = param1.parent;
               _loc4_++;
            }
            applyCallback(param2,_loc3_);
         },null,[callback]);
      }
      
      private function applyCallback(param1:Function, param2:Array) : void
      {
         var callback:Function = param1;
         var argArray:Array = param2;
         if(callback != null && callback.length - argArray.length == 1)
         {
            argArray.push(function():*
            {
               close();
            });
         }
         else
         {
            close();
         }
         InteractUtil.applyCallback(callback,argArray);
      }
   }
}

