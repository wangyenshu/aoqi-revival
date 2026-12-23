// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public class SulingEffectDefine
   {
      
      private static const KEYS:Array = ["bj","fb","mz","sb","pj","gd","qh","dk"];
      
      public static const CN_KEYS:Array = ["暴击率","防暴率","命中率","闪避率","破击率","格挡率","强化之力","抵抗之力"];
      
      private var _id:int;
      
      private var _threshold:Object;
      
      private var _effect:Object;
      
      private var _effectCaculte:Object;
      
      private var _noTrigger:Object;
      
      public function SulingEffectDefine(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String, param7:String, param8:String, param9:String, param10:String, param11:String, param12:String, param13:String, param14:String, param15:String, param16:String, param17:String, param18:String, param19:String, param20:String, param21:String, param22:String, param23:String, param24:String, param25:String, param26:String, param27:String, param28:String, param29:String, param30:String, param31:String, param32:String, param33:String)
      {
         var id:int = param1;
         var bjThreshold:String = param2;
         var fbThreshold:String = param3;
         var mzThreshold:String = param4;
         var sbThreshold:String = param5;
         var pjThreshold:String = param6;
         var gdThreshold:String = param7;
         var qhThreshold:String = param8;
         var dkThreshold:String = param9;
         var bjEffect:String = param10;
         var fbEffect:String = param11;
         var mzEffect:String = param12;
         var sbEffect:String = param13;
         var pjEffect:String = param14;
         var gdEffect:String = param15;
         var qhEffect:String = param16;
         var dkEffect:String = param17;
         var bjCaculate:String = param18;
         var fbCaculate:String = param19;
         var mzCaculate:String = param20;
         var sbCaculate:String = param21;
         var pjCaculate:String = param22;
         var gdCaculate:String = param23;
         var qhCaculate:String = param24;
         var dkCaculate:String = param25;
         var bjNT:String = param26;
         var fbNT:String = param27;
         var mzNT:String = param28;
         var sbNT:String = param29;
         var pjNT:String = param30;
         var gdNT:String = param31;
         var qhNT:String = param32;
         var dkNT:String = param33;
         this._noTrigger = {};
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
         this._threshold["qh"] = qhThreshold.split("|").map(function(... rest):Number
         {
            return Number(rest[0]);
         });
         this._threshold["dk"] = dkThreshold.split("|").map(function(... rest):Number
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
         this._effect["qh"] = qhEffect.split("|");
         this._effect["dk"] = dkEffect.split("|");
         this._effectCaculte = {};
         this._effectCaculte["bj"] = bjCaculate.split("|");
         this._effectCaculte["fb"] = fbCaculate.split("|");
         this._effectCaculte["mz"] = mzCaculate.split("|");
         this._effectCaculte["sb"] = sbCaculate.split("|");
         this._effectCaculte["pj"] = pjCaculate.split("|");
         this._effectCaculte["gd"] = gdCaculate.split("|");
         this._effectCaculte["qh"] = qhCaculate.split("|");
         this._effectCaculte["dk"] = dkCaculate.split("|");
         this._noTrigger["bj"] = bjNT;
         this._noTrigger["fb"] = fbNT;
         this._noTrigger["mz"] = mzNT;
         this._noTrigger["sb"] = sbNT;
         this._noTrigger["pj"] = pjNT;
         this._noTrigger["gd"] = gdNT;
         this._noTrigger["qh"] = qhNT;
         this._noTrigger["dk"] = dkNT;
      }
      
      public function get id() : int
      {
         return this._id;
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
         var _loc8_:* = "";
         if(_loc5_ == 0)
         {
            return this._noTrigger[_loc3_];
         }
         if(_loc5_ <= _loc7_.length)
         {
            _loc8_ = _loc7_[_loc5_ - 1];
         }
         var _loc9_:* = this._effectCaculte[_loc3_];
         var _loc10_:* = this.calcAttribute(_loc9_[_loc5_ - 1],param2);
         return _loc8_.replace("#V" + _loc5_ + "#",Math.ceil(_loc10_ * 100));
      }
      
      public function calcAttribute(param1:String, param2:Number) : Number
      {
         var _loc3_:String = this.extractExpression(param1);
         if(_loc3_ == "")
         {
            return param2;
         }
         var _loc4_:String = param2.toString() + _loc3_;
         return this.evalExpression(_loc4_);
      }
      
      private function extractExpression(param1:String) : String
      {
         var _loc2_:RegExp = /[\+\-\*\/\(\)0-9\.]+.*$/;
         var _loc3_:Object = _loc2_.exec(param1);
         return Boolean(_loc3_) ? _loc3_[0] : "";
      }
      
      private function evalExpression(param1:String) : Number
      {
         param1 = param1.replace(/\s+/g,"");
         return this.parseExpr(param1);
      }
      
      private function parseExpr(param1:String) : Number
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         _loc2_ = param1.length - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = param1.charAt(_loc2_);
            if(_loc3_ == ")")
            {
               _loc4_++;
            }
            else if(_loc3_ == "(")
            {
               _loc4_--;
            }
            else if(_loc4_ == 0 && (_loc3_ == "+" || _loc3_ == "-"))
            {
               return this.parseExpr(param1.substring(0,_loc2_)) + (_loc3_ == "+" ? 1 : -1) * this.parseTerm(param1.substring(_loc2_ + 1));
            }
            _loc2_--;
         }
         return this.parseTerm(param1);
      }
      
      private function parseTerm(param1:String) : Number
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc4_:int = 0;
         _loc2_ = param1.length - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = param1.charAt(_loc2_);
            if(_loc3_ == ")")
            {
               _loc4_++;
            }
            else if(_loc3_ == "(")
            {
               _loc4_--;
            }
            else if(_loc4_ == 0 && (_loc3_ == "*" || _loc3_ == "/"))
            {
               _loc5_ = this.parseTerm(param1.substring(0,_loc2_));
               _loc6_ = this.parseFactor(param1.substring(_loc2_ + 1));
               return _loc3_ == "*" ? _loc5_ * _loc6_ : _loc5_ / _loc6_;
            }
            _loc2_--;
         }
         return this.parseFactor(param1);
      }
      
      private function parseFactor(param1:String) : Number
      {
         while(param1.charAt(0) == "(" && param1.charAt(param1.length - 1) == ")")
         {
            param1 = param1.substring(1,param1.length - 1);
         }
         var _loc2_:Number = Number(param1);
         if(!isNaN(_loc2_))
         {
            return _loc2_;
         }
         return this.parseExpr(param1);
      }
   }
}

