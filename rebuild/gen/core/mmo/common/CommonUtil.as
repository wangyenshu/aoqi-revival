// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.adobe.images.JPGEncoder;
   import com.greensock.TweenLite;
   import flash.display.*;
   import flash.events.TimerEvent;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.net.FileReference;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   
   public class CommonUtil
   {
      
      public function CommonUtil()
      {
         super();
      }
      
      public static function saveBitmap(param1:BitmapData, param2:String = "test", param3:String = ".jpg", param4:int = 80) : void
      {
         var _loc5_:JPGEncoder = new JPGEncoder(param4);
         var _loc6_:ByteArray = _loc5_.encode(param1);
         var _loc7_:FileReference = new FileReference();
         _loc7_.save(_loc6_,param2 + param3);
      }
      
      public static function callBack(param1:Function, param2:Array = null) : void
      {
         if(param1 != null)
         {
            param1.apply(null,param2);
         }
      }
      
      public static function addFrameScript(param1:MovieClip, param2:int, param3:Function, param4:Array = null) : void
      {
         var mv:MovieClip = param1;
         var frame:int = param2;
         var nextFun:Function = param3;
         var params:Array = param4;
         mv.addFrameScript(frame,function():*
         {
            mv.addFrameScript(frame,null);
            callBack(nextFun,params);
         });
      }
      
      public static function hideMC(param1:DisplayObject) : void
      {
         DisplayUtil.stop(param1);
         if(param1 != null)
         {
            param1.visible = false;
         }
      }
      
      public static function showMC(param1:DisplayObject) : void
      {
         DisplayUtil.play(param1);
         param1.visible = true;
      }
      
      public static function removeAllChild(param1:DisplayObjectContainer) : void
      {
         if(Boolean(param1))
         {
            while(param1.numChildren > 0)
            {
               param1.removeChildAt(0);
            }
         }
      }
      
      public static function isIntNumber(param1:String) : Boolean
      {
         if(!param1 || param1.length < 1)
         {
            return false;
         }
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            if(param1.charCodeAt(_loc2_) < 48 || param1.charCodeAt(_loc2_) > 57)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public static function isFloatNumber(param1:String) : Boolean
      {
         var _loc2_:Array = [];
         if(!param1 || param1.length < 1)
         {
            return false;
         }
         _loc2_ = param1.split(".");
         if(_loc2_.length != 2)
         {
            return false;
         }
         if(isIntNumber(_loc2_[0]) && isIntNumber(_loc2_[1]))
         {
            return true;
         }
         return false;
      }
      
      public static function isNumber(param1:String) : Boolean
      {
         if(isIntNumber(param1) || isFloatNumber(param1))
         {
            return true;
         }
         return false;
      }
      
      public static function getIntFromStr(param1:String) : int
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            if(param1.charCodeAt(_loc2_) >= 48 && param1.charCodeAt(_loc2_) <= 57)
            {
               return int(param1.substr(_loc2_));
            }
            _loc2_++;
         }
         return -1;
      }
      
      public static function getFirstIntFromStr(param1:String) : int
      {
         var _loc2_:int = -1;
         var _loc3_:int = param1.length;
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            if(_loc2_ == -1 && charCodeIsNum(param1.charCodeAt(_loc4_)))
            {
               _loc2_ = _loc4_;
            }
            if(_loc2_ != -1 && !charCodeIsNum(param1.charCodeAt(_loc4_)))
            {
               _loc3_ = _loc4_;
               break;
            }
            _loc4_++;
         }
         if(_loc2_ == -1)
         {
            return -1;
         }
         return int(param1.substring(_loc2_,_loc3_));
      }
      
      public static function getNumFromStr(param1:String) : Number
      {
         var _loc2_:int = param1.indexOf(".");
         var _loc3_:int = 0;
         var _loc4_:int = getFirstIntFromStr(param1) == -1 ? 0 : getFirstIntFromStr(param1);
         if(-1 != _loc2_)
         {
            _loc3_ = _loc2_;
         }
         var _loc5_:int = -1;
         var _loc6_:int = param1.length;
         var _loc7_:int = _loc3_;
         while(_loc7_ < param1.length)
         {
            if(_loc5_ == -1 && charCodeIsNum(param1.charCodeAt(_loc7_)))
            {
               _loc5_ = _loc7_;
            }
            if(_loc5_ != -1 && !charCodeIsNum(param1.charCodeAt(_loc7_)))
            {
               _loc6_ = _loc7_;
               break;
            }
            _loc7_++;
         }
         var _loc8_:Number = 0;
         if(_loc5_ == _loc3_)
         {
            _loc8_ = _loc4_;
         }
         else
         {
            _loc8_ = Number(param1.substring(_loc5_,_loc6_)) / ((_loc6_ - _loc5_) * 10);
            _loc8_ += _loc4_;
         }
         return _loc8_;
      }
      
      public static function getFirstNumber(param1:String) : Number
      {
         var _loc2_:int = param1.indexOf(".");
         if(_loc2_ == -1)
         {
            return getFirstIntFromStr(param1);
         }
         var _loc3_:String = param1.substring(0,_loc2_);
         var _loc4_:String = param1.substring(_loc2_,param1.length);
         var _loc5_:int = getFirstIntFromStr(_loc3_);
         var _loc6_:int = getFirstIntFromStr(_loc4_);
         return parseFloat(_loc5_ + "." + _loc6_);
      }
      
      public static function charCodeIsNum(param1:Number) : Boolean
      {
         return param1 >= 48 && param1 <= 57;
      }
      
      public static function setScore(param1:Sprite, param2:int, param3:Boolean = true, param4:Boolean = false) : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc11_:MovieClip = null;
         if(param1 == null)
         {
            return;
         }
         var _loc5_:int = Math.abs(param2);
         var _loc8_:int = -1;
         var _loc9_:int = param1.numChildren - 1;
         while(_loc9_ >= 0)
         {
            _loc11_ = param1.getChildByName("mcScore" + _loc9_) as MovieClip;
            if(_loc11_ != null)
            {
               _loc6_ = Math.pow(10,_loc9_);
               _loc7_ = int(_loc5_ / _loc6_);
               if(_loc7_ == 0)
               {
                  if(_loc9_ > 0 && _loc9_ > _loc8_ && param3 == true)
                  {
                     _loc11_.visible = false;
                  }
                  else
                  {
                     _loc11_.visible = true;
                  }
               }
               else
               {
                  if(_loc8_ == -1)
                  {
                     _loc8_ = _loc9_;
                  }
                  _loc11_.visible = true;
               }
               _loc11_.gotoAndStop(_loc7_ + 1);
               _loc5_ -= _loc7_ * _loc6_;
            }
            _loc9_--;
         }
         var _loc10_:MovieClip = param1.getChildByName("mcScore" + (_loc8_ + 1)) as MovieClip;
         if(param2 != 0 && _loc10_ != null)
         {
            if(param2 < 0 && _loc10_.totalFrames >= 11)
            {
               _loc10_.visible = true;
               _loc10_.gotoAndStop(11);
            }
            else if(param4 && _loc10_.totalFrames >= 12)
            {
               _loc10_.visible = true;
               _loc10_.gotoAndStop(12);
            }
         }
         checkDigitillegal(param1,param2);
      }
      
      public static function setScoreLeft(param1:Sprite, param2:int) : void
      {
         var _loc6_:MovieClip = null;
         var _loc7_:int = 0;
         var _loc3_:String = param2 + "";
         var _loc4_:Array = [];
         var _loc5_:int = param1.numChildren - 1;
         while(_loc5_ >= 0)
         {
            _loc6_ = param1.getChildByName("mcScore" + _loc5_) as MovieClip;
            if(_loc6_ != null)
            {
               _loc4_.push(_loc6_);
            }
            _loc5_--;
         }
         _loc5_ = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(_loc5_ >= _loc3_.length)
            {
               MovieClip(_loc4_[_loc5_]).visible = false;
            }
            else
            {
               _loc7_ = int(_loc3_.charAt(_loc5_));
               MovieClip(_loc4_[_loc5_]).gotoAndStop(_loc7_ + 1);
               MovieClip(_loc4_[_loc5_]).visible = true;
            }
            _loc5_++;
         }
         checkDigitillegal(param1,param2);
      }
      
      private static function checkDigitillegal(param1:Sprite, param2:int) : void
      {
         var _loc5_:DisplayObject = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < param1.numChildren)
         {
            _loc5_ = param1.getChildAt(_loc4_);
            if(_loc5_.name.indexOf("mcScore") >= 0)
            {
               _loc3_++;
            }
            _loc4_++;
         }
         if(param2.toString().length > _loc3_)
         {
            throw new Error("setScore有误，数字资源位数不足，score=" + param2 + " mc位数=" + _loc3_ + " 元件名字=" + param1.name);
         }
      }
      
      public static function setLeftSecond(param1:Sprite, param2:int) : void
      {
         if(param1 == null)
         {
            return;
         }
         var _loc3_:Sprite = param1.getChildByName("mc_hour") as Sprite;
         var _loc4_:Sprite = param1.getChildByName("mc_minute") as Sprite;
         var _loc5_:Sprite = param1.getChildByName("mc_second") as Sprite;
         if(param2 < 0)
         {
            param2 = 0;
         }
         var _loc6_:int = param2 / 3600;
         var _loc7_:int = param2 % 3600 / 60;
         var _loc8_:int = param2 % 60;
         if(_loc3_ != null)
         {
            setScore(_loc3_,_loc6_,false);
         }
         if(_loc4_ != null)
         {
            setScore(_loc4_,_loc7_,false);
         }
         if(_loc5_ != null)
         {
            setScore(_loc5_,_loc8_,false);
         }
      }
      
      public static function removeItemIcon(param1:DisplayObjectContainer, param2:String, param3:Boolean = false) : void
      {
         var _loc5_:DisplayObject = null;
         var _loc4_:int = param1.numChildren - 1;
         while(_loc4_ >= 0)
         {
            _loc5_ = param1.getChildAt(_loc4_);
            if(_loc5_.name == param2 || param3 && _loc5_.name.indexOf(param2) == 0)
            {
               param1.removeChildAt(_loc4_);
            }
            _loc4_--;
         }
      }
      
      public static function addIcon(param1:DisplayObject, param2:DisplayObjectContainer, param3:Number = 0) : void
      {
         DisplayUtil.scaleDisplay(param1,param2.width,param2.height);
         param1.x = 0.5 * (param2.width - param1.width);
         param1.y = 0.5 * (param2.height - param1.height);
         param2.addChild(param1);
      }
      
      public static function setProMc(param1:MovieClip, param2:Number, param3:Number, param4:Boolean = true) : void
      {
         if(param4)
         {
            setProMcStep(param1,param2,0,param3,1,param1.totalFrames);
         }
         else
         {
            setProMcStep(param1,param2,0,param3,param1.totalFrames,1);
         }
      }
      
      public static function setProMcStep(param1:MovieClip, param2:Number, param3:Number, param4:Number, param5:int, param6:int) : void
      {
         if(param4 - param3 == 0)
         {
            param1.gotoAndStop(param6);
         }
         else
         {
            param1.gotoAndStop(int((param2 - param3) / (param4 - param3) * (param6 - param5) + param5));
         }
      }
      
      public static function setProMcByStepList(param1:MovieClip, param2:Number, param3:Array, param4:Boolean = true) : void
      {
         var _loc5_:int = param3.length - 1;
         var _loc6_:int = 0;
         while(_loc6_ < param3.length)
         {
            if(param2 >= param3[_loc6_][0] && param2 <= param3[_loc6_][1])
            {
               _loc5_ = _loc6_;
               break;
            }
            _loc6_++;
         }
         if(param4)
         {
            setProMcStep(param1,param2,param3[_loc5_][0],param3[_loc5_][1],param3[_loc5_][2],param3[_loc5_][3]);
         }
         else
         {
            setProMcStep(param1,param2,param3[_loc5_][0],param3[_loc5_][1],param3[_loc5_][3],param3[_loc5_][2]);
         }
      }
      
      public static function playMV(param1:MovieClip, param2:DisplayObjectContainer, param3:Function = null, param4:Array = null) : *
      {
         var mc:MovieClip = param1;
         var container:DisplayObjectContainer = param2;
         var nextFun:Function = param3;
         var params:Array = param4;
         container.addChild(mc);
         mc.addFrameScript(mc.totalFrames - 1,function():*
         {
            mc.addFrameScript(mc.totalFrames - 1,null);
            DisplayUtil.stopAndRemove(mc);
            callBack(nextFun,params);
         });
      }
      
      public static function playInnerMv(param1:MovieClip, param2:int, param3:String, param4:int = 0, param5:Function = null, param6:Boolean = false) : void
      {
         var mc:MovieClip = param1;
         var childFrame:int = param2;
         var childName:String = param3;
         var afterFrame:int = param4;
         var next:Function = param5;
         var autoRemove:Boolean = param6;
         mc.addFrameScript(childFrame - 1,function():void
         {
            var child:MovieClip = null;
            mc.addFrameScript(childFrame - 1,null);
            child = mc.getChildByName(childName) as MovieClip;
            child.addFrameScript(child.totalFrames - 1,function():void
            {
               child.addFrameScript(child.totalFrames - 1,null);
               if(0 == afterFrame)
               {
                  DisplayUtil.stop(mc);
               }
               else
               {
                  mc.gotoAndStop(afterFrame);
               }
               if(null != next)
               {
                  next.apply();
               }
               if(autoRemove)
               {
                  DisplayUtil.stopAndRemove(mc);
               }
            });
         });
         mc.gotoAndStop(childFrame);
      }
      
      public static function getRandomPos(param1:Rectangle, param2:Matrix = null) : Point
      {
         var _loc3_:Point = new Point();
         _loc3_.x = param1.left + Math.random() * param1.width;
         _loc3_.y = param1.top + Math.random() * param1.height;
         if(param2 != null)
         {
            _loc3_ = param2.transformPoint(_loc3_);
         }
         return _loc3_;
      }
      
      public static function getRotateByPxy(param1:Number, param2:Number, param3:Number) : Point
      {
         var _loc4_:Number = Math.cos(param3) * param1 - Math.sin(param3) * param2;
         var _loc5_:Number = Math.cos(param3) * param2 + Math.sin(param3) * param1;
         return new Point(_loc4_,_loc5_);
      }
      
      public static function getRotateByPt(param1:Point, param2:Number) : Point
      {
         return getRotateByPxy(param1.x,param1.y,param2);
      }
      
      public static function clamp(param1:Number, param2:Number, param3:Number) : Number
      {
         if(param1 < param2)
         {
            return param2;
         }
         if(param1 > param3)
         {
            return param3;
         }
         return param1;
      }
      
      public static function clampByArray(param1:Number, param2:Array) : Number
      {
         if(param1 < param2[0])
         {
            return param2[0];
         }
         if(param1 > param2[1])
         {
            return param2[1];
         }
         return param1;
      }
      
      public static function gotoFrame(param1:MovieClip, param2:Object) : void
      {
         if(param2 is String && param1.currentLabel != param2 || param2 is int && param1.currentFrame != param2)
         {
            param1.gotoAndStop(param2);
         }
      }
      
      public static function getSize(param1:Object) : int
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         for each(_loc3_ in param1)
         {
            _loc2_++;
         }
         return _loc2_;
      }
      
      public static function getDictSize(param1:Dictionary) : int
      {
         var _loc3_:* = undefined;
         var _loc2_:int = 0;
         for each(_loc3_ in param1)
         {
            if(_loc3_ != null)
            {
               _loc2_++;
            }
         }
         return _loc2_;
      }
      
      public static function setColorChange(param1:String, param2:String = "FF0000") : String
      {
         return "<b><FONT COLOR=\'#" + param2 + "\'>" + param1 + "</FONT></b>";
      }
      
      public static function setNumMc(param1:MovieClip, param2:int, param3:int) : void
      {
         var _loc4_:String = "";
         var _loc5_:int = 0;
         while(_loc5_ < param3)
         {
            _loc4_ += "0";
            _loc5_++;
         }
         _loc4_ += param2;
         var _loc6_:int = 0;
         while(_loc6_ < param3)
         {
            param1["num" + _loc6_].gotoAndStop(int(_loc4_.charAt(_loc4_.length - 1 - _loc6_)) + 1);
            _loc6_++;
         }
      }
      
      public static function getRandomIndex(param1:Array) : int
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc3_ += param1[_loc4_];
            _loc4_++;
         }
         var _loc5_:int = Math.floor(Math.random() * _loc3_);
         var _loc6_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < param1.length)
         {
            _loc6_ += param1[_loc4_];
            if(_loc5_ < _loc6_)
            {
               _loc2_ = _loc4_;
               break;
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function playToEnd(param1:MovieClip, param2:Function = null, param3:Array = null) : void
      {
         var mc:MovieClip = param1;
         var callBackFunc:Function = param2;
         var params:Array = param3;
         mc.gotoAndPlay(1);
         mc.addFrameScript(mc.totalFrames - 1,function():*
         {
            mc.addFrameScript(mc.totalFrames - 1,null);
            DisplayUtil.stop(mc);
            callBack(callBackFunc,params);
         });
      }
      
      public static function rollDigit(param1:DisplayObject, param2:Number, param3:Number, param4:Number = 1, param5:Function = null) : void
      {
         var obj:Object = null;
         var onUpdate:Function = null;
         var digitObj:DisplayObject = param1;
         var currNum:Number = param2;
         var targetNum:Number = param3;
         var rollSeconds:Number = param4;
         var onEveryFrame:Function = param5;
         onUpdate = function():void
         {
            if(digitObj is Sprite)
            {
               CommonUtil.setScore(Sprite(digitObj),int(obj.currNum),false);
            }
            else if(digitObj is TextField)
            {
               TextField(digitObj).text = int(obj.currNum) + "";
            }
            if(null != onEveryFrame)
            {
               onEveryFrame.apply(null,[obj.currNum]);
            }
         };
         if(null == digitObj)
         {
            return;
         }
         obj = {"currNum":currNum};
         TweenLite.to(obj,rollSeconds,{
            "currNum":targetNum,
            "onUpdate":onUpdate
         });
      }
      
      public static function getNumFromMc(param1:Sprite) : int
      {
         var _loc5_:MovieClip = null;
         var _loc2_:int = 0;
         var _loc3_:int = 1;
         var _loc4_:int = 0;
         while(_loc4_ < param1.numChildren)
         {
            _loc5_ = param1.getChildByName("mcScore" + _loc4_) as MovieClip;
            if(null == _loc5_ || _loc5_.currentFrame > 10)
            {
               return _loc2_;
            }
            _loc2_ += (_loc5_.currentFrame - 1) * _loc3_;
            _loc3_ *= 10;
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function applyGray(param1:DisplayObject, param2:Boolean = true) : void
      {
         if(!param1)
         {
            return;
         }
         if(param2)
         {
            DisplayUtil.applyGray(param1);
         }
         else
         {
            DisplayUtil.clearFilters(param1);
         }
      }
      
      public static function getNumDesc(param1:Number, param2:int = 0, param3:String = "万", param4:String = "亿", param5:int = 0) : String
      {
         if(param1 < 10000)
         {
            return int(param1).toString();
         }
         if(param1 < 10000 * 10000)
         {
            return getNumPrecisionDesc(param1 / 10000,param2,param5) + param3;
         }
         return getNumPrecisionDesc(param1 / (10000 * 10000),param2,param5) + param4;
      }
      
      private static function getNumPrecisionDesc(param1:Number, param2:int, param3:int) : Number
      {
         var _loc4_:Number = Math.pow(10,param2);
         if(param3 == 0)
         {
            return Math.floor(param1 * _loc4_) / _loc4_;
         }
         if(param3 == 1)
         {
            return Math.ceil(param1 * _loc4_) / _loc4_;
         }
         return Math.round(param1 * _loc4_) / _loc4_;
      }
      
      public static function throwErrorNextTime(param1:Error, param2:Number) : void
      {
         var err:Error = null;
         var e:Error = param1;
         var delay:Number = param2;
         err = e;
         var timer:Timer = new Timer(delay,1);
         timer.addEventListener(TimerEvent.TIMER_COMPLETE,function():*
         {
            throw err;
         });
         timer.start();
      }
      
      public static function confuseArray(param1:Array, param2:Boolean = false) : Array
      {
         var _loc6_:int = 0;
         var _loc7_:* = undefined;
         var _loc3_:Array = param2 ? param1 : param1.concat();
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = int(Math.random() * _loc4_);
            _loc7_ = _loc3_[_loc5_];
            _loc3_[_loc5_] = _loc3_[_loc6_];
            _loc3_[_loc6_] = _loc7_;
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function getRandomElements(param1:Array, param2:int) : Array
      {
         var _loc3_:Array = confuseArray(param1);
         if(param2 >= _loc3_.length)
         {
            return _loc3_;
         }
         _loc3_.splice(param2,_loc3_.length - param2);
         return _loc3_;
      }
      
      public static function copy(param1:Object) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:ByteArray = new ByteArray();
         _loc3_.writeObject(param1);
         _loc3_.position = 0;
         return _loc3_.readObject();
      }
      
      public static function setTextByLetterSpacing(param1:TextField, param2:*, param3:int = 3) : void
      {
         var _loc4_:TextFormat = param1.defaultTextFormat;
         _loc4_.letterSpacing = param3;
         param1.text = "" + param2;
         param1.setTextFormat(_loc4_);
      }
      
      public static function getFrameByName(param1:MovieClip, param2:String) : int
      {
         var _loc5_:FrameLabel = null;
         var _loc3_:Array = param1.currentLabels;
         var _loc4_:uint = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_.name == param2)
            {
               return _loc5_.frame;
            }
            _loc4_++;
         }
         return -1;
      }
      
      public static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
   }
}

