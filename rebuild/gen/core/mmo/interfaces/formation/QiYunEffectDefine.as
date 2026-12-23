// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public class QiYunEffectDefine
   {
      
      private static const KEYS:Array = ["bj","fb","mz","sb","pj","gd"];
      
      public static const CN_KEYS:Array = ["暴击率","防暴率","命中率","闪避率","破击率","格挡率"];
      
      public static const NO_EFFECT_DESC:String = "未触发";
      
      private var _id:int;
      
      private var _threshold:Object;
      
      private var _effect:Object;
      
      public function QiYunEffectDefine(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String, param7:String, param8:String, param9:String, param10:String, param11:String, param12:String, param13:String)
      {
         var id:int = param1;
         var bjThreshold:String = param2;
         var fbThreshold:String = param3;
         var mzThreshold:String = param4;
         var sbThreshold:String = param5;
         var pjThreshold:String = param6;
         var gdThreshold:String = param7;
         var bjEffect:String = param8;
         var fbEffect:String = param9;
         var mzEffect:String = param10;
         var sbEffect:String = param11;
         var pjEffect:String = param12;
         var gdEffect:String = param13;
         super();
         this._id = id;
         this._threshold = {};
         this._threshold["bj"] = bjThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._threshold["fb"] = fbThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._threshold["mz"] = mzThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._threshold["sb"] = sbThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._threshold["pj"] = pjThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._threshold["gd"] = gdThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._effect = {};
         this._effect["bj"] = bjEffect.split("|");
         this._effect["fb"] = fbEffect.split("|");
         this._effect["mz"] = mzEffect.split("|");
         this._effect["sb"] = sbEffect.split("|");
         this._effect["pj"] = pjEffect.split("|");
         this._effect["gd"] = gdEffect.split("|");
      }
      
      public function getKeyString(param1:*) : String
      {
         var _loc2_:String = null;
         if(param1 is int)
         {
            _loc2_ = KEYS[param1];
         }
         else if(param1 is String)
         {
            if(KEYS.indexOf(param1) != -1)
            {
               _loc2_ = param1;
            }
         }
         return _loc2_;
      }
      
      public function getThresholdByKey(param1:*) : Array
      {
         var _loc2_:String = this.getKeyString(param1);
         if(_loc2_ != null)
         {
            return this._threshold[_loc2_];
         }
         return null;
      }
      
      public function getDescByKey(param1:*) : Array
      {
         var _loc2_:String = this.getKeyString(param1);
         if(_loc2_ != null)
         {
            return this._effect[_loc2_];
         }
         return null;
      }
      
      public function getDescByValueAndNumKey(param1:int, param2:Number) : String
      {
         return this.getDescByValue(KEYS[param1],param2);
      }
      
      public function getDescByValue(param1:String, param2:Number) : String
      {
         var _loc3_:String = this.getKeyString(param1);
         if(_loc3_ == null)
         {
            return "";
         }
         var _loc4_:Array = this._threshold[_loc3_];
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         while(_loc6_ < _loc4_.length)
         {
            if(param2 < _loc4_[_loc6_])
            {
               break;
            }
            _loc5_++;
            _loc6_++;
         }
         var _loc7_:Array = this._effect[_loc3_];
         if(_loc5_ == 0)
         {
            return NO_EFFECT_DESC;
         }
         if(_loc5_ > _loc7_.length)
         {
            throw new Error("神运技气运方案" + this._id + "阈值个数与效果个数不匹配");
         }
         return _loc7_[_loc5_ - 1];
      }
      
      public function get id() : int
      {
         return this._id;
      }
   }
}

