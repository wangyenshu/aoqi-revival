// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.events.EventDispatcher;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.utils.panel.helper.ClickHelper;
   
   public dynamic class ClickMap
   {
      
      public function ClickMap()
      {
         super();
      }
      
      public static function initS(param1:ClickHelper, param2:Object, param3:ISetResPacker = null) : void
      {
         var _loc4_:String = null;
         var _loc5_:Function = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         for(_loc4_ in param2)
         {
            _loc5_ = param2[_loc4_];
            _loc6_ = _loc4_;
            if(_loc5_ != null)
            {
               _loc7_ = null;
               if(_loc4_.length > 0 && _loc4_.charAt(0) == "~")
               {
                  _loc8_ = _loc4_.indexOf("~",1);
                  if(_loc8_ != -1)
                  {
                     _loc7_ = _loc4_.substring(1,_loc8_);
                     _loc6_ = _loc4_.substring(_loc8_ + 1);
                  }
               }
               if(_loc7_ != null)
               {
                  regClickFuncByFlag(param1,_loc7_,_loc6_,_loc5_,param3);
               }
               else if(_loc5_.length != 0)
               {
                  param1.regRegexFunc(_loc6_,_loc5_);
               }
               else
               {
                  param1.regClickFunc(_loc6_,_loc5_);
               }
            }
         }
      }
      
      private static function regClickFuncByFlag(param1:ClickHelper, param2:String, param3:String, param4:Function, param5:ISetResPacker) : void
      {
         var ch:ClickHelper = param1;
         var flag:String = param2;
         var targetName:String = param3;
         var callback:Function = param4;
         var setResPacker:ISetResPacker = param5;
         if(flag.match(/[NIT_]+/) == null)
         {
            throw new Error("Not support flag \"" + flag + "\"");
         }
         if(flag == "_")
         {
            ch.regClickFunc(targetName,callback);
            return;
         }
         ch.regRegexFuncWithTarget(targetName,function(param1:*):*
         {
            var _loc4_:Boolean = false;
            var _loc5_:String = null;
            var _loc2_:Array = [];
            var _loc3_:int = 0;
            while(_loc3_ < flag.length)
            {
               _loc4_ = param1 is GObject;
               _loc5_ = _loc4_ ? (param1 as GObject).name : (param1 as DisplayObject).name;
               switch(flag.charAt(_loc3_))
               {
                  case "_":
                     break;
                  case "I":
                     _loc2_.push(_loc5_.split("_")[1]);
                     break;
                  case "N":
                     _loc2_.push(_loc5_);
                     break;
                  case "T":
                     _loc2_.push(param1);
               }
               if(_loc4_)
               {
                  param1 = (setResPacker as SetGResPacker).getParent(param1);
               }
               else
               {
                  param1 = (param1 as DisplayObject).parent;
               }
               _loc3_++;
            }
            callback.apply(null,_loc2_);
         });
      }
      
      public function init(param1:ClickHelper, param2:ISetResPacker = null) : void
      {
         initS(param1,this,param2);
      }
      
      public function gen(param1:EventDispatcher, param2:ISetResPacker = null) : ClickHelper
      {
         var _loc3_:ClickHelper = new ClickHelper(param1);
         _loc3_.setStateButtonEnbale(false);
         initS(_loc3_,this,param2);
         return _loc3_;
      }
   }
}

