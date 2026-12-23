// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.PixelSnapping;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.common.vsp.FC;
   
   public class NumberUtil
   {
      
      private static var _instance:NumberUtil;
      
      private static const INDEX_OF_PLUS:int = 10;
      
      private static const INDEX_OF_MINUS:int = 11;
      
      private static const INDEX_OF_HEAD:int = 12;
      
      private static const INDEX_OF_TAIL:int = 13;
      
      private var _container2xArr:Dictionary = new Dictionary(false);
      
      public function NumberUtil()
      {
         super();
      }
      
      public static function get instance() : NumberUtil
      {
         if(_instance == null)
         {
            _instance = new NumberUtil();
         }
         return _instance;
      }
      
      public static function setNumMc(param1:MovieClip, param2:int, param3:int = 3, param4:int = 1) : void
      {
         var _loc6_:MovieClip = null;
         var _loc7_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:int = 0;
         var _loc16_:int = 0;
         if(param1 == null)
         {
            return;
         }
         if(param2 < 0)
         {
            param2 = 0;
         }
         var _loc5_:Array = new Array();
         var _loc8_:Array = [];
         _loc7_ = 0;
         while(_loc7_ < 20)
         {
            _loc6_ = param1.getChildByName("num" + _loc7_.toString()) as MovieClip;
            if(_loc6_ == null)
            {
               break;
            }
            _loc6_.visible = true;
            _loc6_.gotoAndStop(1);
            _loc5_.push(_loc6_);
            _loc8_.push(true);
            _loc7_++;
         }
         _loc7_ = 0;
         var _loc9_:int = param2;
         while(_loc9_ > 0)
         {
            if(_loc7_ == _loc5_.length)
            {
               break;
            }
            _loc11_ = _loc9_ % 10;
            MovieClip(_loc5_[_loc7_]).gotoAndStop(_loc11_ + 1);
            _loc9_ = Math.floor(_loc9_ / 10);
            _loc7_++;
         }
         _loc7_ = _loc7_ < param4 ? param4 : _loc7_;
         var _loc10_:int = int(_loc5_.length);
         if(param3 == 2)
         {
            while(_loc7_ < _loc10_)
            {
               MovieClip(_loc5_[_loc7_]).visible = false;
               _loc8_[_loc7_] = false;
               _loc7_++;
            }
         }
         if(param3 == 1)
         {
            _loc7_--;
            _loc12_ = _loc10_ - 1;
            while(_loc7_ >= 0)
            {
               _loc13_ = MovieClip(_loc5_[_loc7_]).currentFrame;
               MovieClip(_loc5_[_loc12_]).gotoAndStop(_loc13_);
               _loc12_--;
               _loc7_--;
            }
            while(_loc12_ >= 0)
            {
               MovieClip(_loc5_[_loc12_]).visible = false;
               _loc8_[_loc12_] = false;
               _loc12_--;
            }
         }
         if(param3 == 3)
         {
            _loc15_ = int((_loc10_ - _loc7_) / 2 + _loc7_) - 1;
            _loc14_ = _loc10_ - 1;
            while(_loc14_ > _loc15_)
            {
               MovieClip(_loc5_[_loc14_]).stop();
               MovieClip(_loc5_[_loc14_]).visible = false;
               _loc8_[_loc15_] = false;
               _loc14_--;
            }
            _loc7_--;
            while(_loc7_ >= 0)
            {
               _loc16_ = MovieClip(_loc5_[_loc7_]).currentFrame;
               MovieClip(_loc5_[_loc15_]).gotoAndStop(_loc16_);
               _loc15_--;
               _loc7_--;
            }
            while(_loc15_ >= 0)
            {
               MovieClip(_loc5_[_loc15_]).visible = false;
               _loc8_[_loc15_] = false;
               _loc15_--;
            }
         }
      }
      
      public static function setSecondNumMc(param1:MovieClip, param2:int) : void
      {
         if(!param1)
         {
            return;
         }
         var _loc3_:int = int(param2 / (60 * 60));
         var _loc4_:int = int(param2 / 60) % 60;
         var _loc5_:int = param2 % 60;
         setNumMc(param1["mcHour"],_loc3_,0);
         setNumMc(param1["mcMin"],_loc4_,0);
         setNumMc(param1["mcSec"],_loc5_,0);
      }
      
      public function getArtNum(param1:Sprite, param2:Number, param3:Number, param4:Boolean = true, param5:Object = null) : Sprite
      {
         var _loc6_:Array = null;
         var _loc7_:String = null;
         if(param5 != null)
         {
            _loc7_ = getQualifiedClassName(param1).replace("::",".");
            if(param5.hasOwnProperty(_loc7_))
            {
               _loc6_ = param5[_loc7_];
            }
            else
            {
               _loc6_ = this.getBitmapDataList(param1,param4);
               param5[_loc7_] = _loc6_;
            }
         }
         else
         {
            _loc6_ = this.getBitmapDataList(param1,param4);
         }
         return this.genArtNum(_loc6_,param2,param3,param4);
      }
      
      public function getArtNumByCacheData(param1:Array, param2:Number, param3:Number, param4:Boolean = true) : Sprite
      {
         return this.genArtNum(param1,param2,param3,param4);
      }
      
      public function getArtNum2(param1:Sprite, param2:Number, param3:Number, param4:Boolean = true, param5:ApplicationDomain = null) : Sprite
      {
         var _loc6_:Array = this.getClsNameList(param1,param4);
         if(param5 == null)
         {
            param5 = ApplicationDomain.currentDomain;
         }
         return this.genArtNum2(_loc6_,param2,param3,param4,param5);
      }
      
      private function getBitmapDataList(param1:Sprite, param2:Boolean) : Array
      {
         var _loc5_:Sprite = null;
         var _loc6_:Bitmap = null;
         var _loc7_:Sprite = null;
         var _loc8_:Bitmap = null;
         var _loc9_:Sprite = null;
         var _loc10_:Bitmap = null;
         var _loc11_:Sprite = null;
         var _loc12_:Bitmap = null;
         var _loc13_:Sprite = null;
         var _loc14_:Bitmap = null;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < 10)
         {
            _loc5_ = param1.getChildByName("num" + _loc4_) as Sprite;
            _loc6_ = DisplayUtil.cacheAsBitmap(_loc5_);
            _loc3_[_loc4_] = _loc6_.bitmapData;
            _loc4_++;
         }
         if(!param2)
         {
            _loc7_ = param1.getChildByName("plus") as Sprite;
            _loc8_ = DisplayUtil.cacheAsBitmap(_loc7_);
            _loc9_ = param1.getChildByName("minus") as Sprite;
            _loc10_ = DisplayUtil.cacheAsBitmap(_loc9_);
            _loc3_[INDEX_OF_PLUS] = _loc8_.bitmapData;
            _loc3_[INDEX_OF_MINUS] = _loc10_.bitmapData;
         }
         if(param1.getChildByName("head") != null)
         {
            _loc11_ = param1.getChildByName("head") as Sprite;
            _loc12_ = DisplayUtil.cacheAsBitmap(_loc11_);
            _loc3_[INDEX_OF_HEAD] = _loc12_.bitmapData;
         }
         if(param1.getChildByName("tail") != null)
         {
            _loc13_ = param1.getChildByName("tail") as Sprite;
            _loc14_ = DisplayUtil.cacheAsBitmap(_loc13_);
            _loc3_[INDEX_OF_TAIL] = _loc14_.bitmapData;
         }
         return _loc3_;
      }
      
      private function getClsNameList(param1:Sprite, param2:Boolean) : Array
      {
         var _loc5_:Sprite = null;
         var _loc6_:String = null;
         var _loc7_:Sprite = null;
         var _loc8_:String = null;
         var _loc9_:Sprite = null;
         var _loc10_:String = null;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < 10)
         {
            _loc5_ = param1.getChildByName("num" + _loc4_) as Sprite;
            _loc6_ = getQualifiedClassName(_loc5_).replace("::",".");
            _loc3_[_loc4_] = _loc6_;
            _loc4_++;
         }
         if(!param2)
         {
            _loc7_ = param1.getChildByName("plus") as Sprite;
            _loc8_ = getQualifiedClassName(_loc7_).replace("::",".");
            _loc9_ = param1.getChildByName("minus") as Sprite;
            _loc10_ = getQualifiedClassName(_loc9_).replace("::",".");
            _loc3_[INDEX_OF_PLUS] = _loc8_;
            _loc3_[INDEX_OF_MINUS] = _loc10_;
         }
         return _loc3_;
      }
      
      public function getArtNumFromMc(param1:MovieClip, param2:Number, param3:Number, param4:Boolean = true) : Sprite
      {
         var _loc8_:DisplayObject = null;
         var _loc9_:Bitmap = null;
         var _loc5_:Array = [];
         var _loc6_:int = param1.totalFrames;
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_)
         {
            param1.gotoAndStop(_loc7_ + 1);
            _loc8_ = param1.getChildAt(0);
            _loc9_ = DisplayUtil.cloneAsBitmap(_loc8_);
            _loc5_.push(_loc9_.bitmapData);
            _loc7_++;
         }
         return this.genArtNum(_loc5_,param2,param3,param4);
      }
      
      private function genArtNum(param1:Array, param2:Number, param3:Number, param4:Boolean) : Sprite
      {
         var _loc9_:Bitmap = null;
         var _loc10_:int = 0;
         var _loc11_:Bitmap = null;
         var _loc12_:String = null;
         var _loc13_:int = 0;
         var _loc14_:Bitmap = null;
         var _loc15_:Bitmap = null;
         var _loc5_:Sprite = new Sprite();
         var _loc6_:Sprite = new Sprite();
         if(param1[INDEX_OF_HEAD] != null)
         {
            _loc9_ = new Bitmap(param1[INDEX_OF_HEAD] as BitmapData);
            _loc6_.addChild(_loc9_);
         }
         if(!param4 && param2 != 0)
         {
            _loc10_ = param2 > 0 ? INDEX_OF_PLUS : INDEX_OF_MINUS;
            _loc11_ = new Bitmap(param1[_loc10_] as BitmapData);
            _loc11_.x = _loc6_.width;
            _loc6_.addChild(_loc11_);
         }
         var _loc7_:String = Math.abs(Math.floor(param2)).toString();
         var _loc8_:int = 0;
         while(_loc8_ < _loc7_.length)
         {
            _loc12_ = _loc7_.charAt(_loc8_);
            _loc13_ = int(_loc12_);
            _loc14_ = new Bitmap(param1[_loc13_] as BitmapData);
            _loc14_.x = _loc6_.width;
            if(_loc8_ > 0)
            {
               _loc14_.x += param3;
            }
            _loc6_.addChild(_loc14_);
            _loc8_++;
         }
         if(param1[INDEX_OF_TAIL] != null)
         {
            _loc15_ = new Bitmap(param1[INDEX_OF_TAIL] as BitmapData);
            _loc15_.x = _loc6_.width;
            _loc6_.addChild(_loc15_);
         }
         this.adjustPosition(_loc6_);
         _loc5_.addChild(_loc6_);
         return _loc5_;
      }
      
      private function genArtNum2(param1:Array, param2:Number, param3:Number, param4:Boolean, param5:ApplicationDomain) : Sprite
      {
         var _loc10_:int = 0;
         var _loc11_:Class = null;
         var _loc12_:MovieClip = null;
         var _loc13_:String = null;
         var _loc14_:int = 0;
         var _loc15_:Class = null;
         var _loc16_:MovieClip = null;
         var _loc6_:Sprite = new Sprite();
         var _loc7_:Sprite = new Sprite();
         param2 = Math.floor(param2);
         if(!param4 && param2 != 0)
         {
            _loc10_ = param2 > 0 ? INDEX_OF_PLUS : INDEX_OF_MINUS;
            _loc11_ = param5.getDefinition(param1[_loc10_] as String) as Class;
            _loc12_ = new _loc11_() as MovieClip;
            _loc12_.addFrameScript(_loc12_.totalFrames - 1,this.genStopFrameScriptFunction(_loc12_));
            _loc7_.addChild(_loc12_);
         }
         var _loc8_:String = Math.abs(param2).toString();
         var _loc9_:int = 0;
         while(_loc9_ < _loc8_.length)
         {
            _loc13_ = _loc8_.charAt(_loc9_);
            _loc14_ = int(_loc13_);
            _loc15_ = param5.getDefinition(param1[_loc14_] as String) as Class;
            _loc16_ = new _loc15_() as MovieClip;
            _loc16_.x = _loc7_.width;
            if(_loc9_ > 0)
            {
               _loc16_.x += param3;
            }
            _loc16_.addFrameScript(_loc16_.totalFrames - 1,this.genStopFrameScriptFunction(_loc16_));
            _loc7_.addChild(_loc16_);
            _loc9_++;
         }
         this.adjustPosition(_loc7_);
         _loc6_.addChild(_loc7_);
         return _loc6_;
      }
      
      private function genStopFrameScriptFunction(param1:MovieClip) : Function
      {
         var movie:MovieClip = param1;
         var fun:Function = function():void
         {
            movie.stop();
         };
         return fun;
      }
      
      private function adjustPosition(param1:Sprite) : void
      {
         param1.x = -param1.width / 2;
         param1.y = -param1.height;
      }
      
      public function setArtNumSimple(param1:GComponent, param2:Number, param3:Boolean = false, param4:* = false) : void
      {
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:GObject = null;
         var _loc17_:Number = NaN;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc5_:Array = [];
         var _loc6_:* = null;
         var _loc7_:int = int(param1.numChildren);
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:* = null;
         _loc8_ = 0;
         while(_loc8_ < _loc7_)
         {
            _loc6_ = param1.getChildAt(_loc8_);
            if(_loc6_ == null || FC(_loc6_).pageCount < 10)
            {
               throw new Error("构造艺术数字失败，子元件必须为10帧MovieClip");
            }
            _loc5_.push(_loc6_);
            _loc8_++;
         }
         _loc5_.sortOn("x",Array.NUMERIC);
         var _loc11_:Array = [];
         var _loc12_:String = param2.toString();
         _loc8_ = _loc7_ - 1;
         _loc9_ = _loc12_.length - 1;
         while(_loc8_ >= 0)
         {
            if(_loc9_ < 0)
            {
               FC(_loc5_[_loc8_]).selectedIndex = 0;
               if(param3)
               {
                  _loc5_[_loc8_].visible = false;
                  if(_loc10_ == null)
                  {
                     _loc10_ = _loc8_;
                  }
               }
            }
            else
            {
               FC(_loc5_[_loc8_]).selectedIndex = parseInt(_loc12_.charAt(_loc9_));
               _loc5_[_loc8_].visible = true;
               _loc11_.push(_loc5_[_loc8_]);
            }
            _loc8_--;
            _loc9_--;
         }
         if(Boolean(param3) && Boolean(param4) && _loc5_.length >= 2)
         {
            _loc13_ = Number(param1.scaleX);
            _loc14_ = Number(param1.scaleY);
            _loc11_.reverse();
            _loc15_ = 0;
            for each(_loc16_ in _loc11_)
            {
               _loc15_ += _loc16_.width * _loc13_;
            }
            _loc17_ = param1.width * _loc13_;
            _loc18_ = (_loc17_ - _loc15_) / 2 / _loc13_;
            _loc19_ = _loc18_;
            for each(_loc16_ in _loc11_)
            {
               _loc16_.x = _loc19_;
               _loc19_ += _loc16_.width;
            }
         }
      }
      
      public function setArtNum(param1:DisplayObjectContainer, param2:Number, param3:Boolean = false, param4:Boolean = false) : void
      {
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:Array = null;
         var _loc19_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc21_:Number = NaN;
         var _loc22_:Number = NaN;
         var _loc23_:int = 0;
         var _loc5_:Array = [];
         var _loc6_:* = null;
         var _loc7_:int = param1.numChildren;
         var _loc8_:int = 0;
         _loc8_ = 0;
         while(_loc8_ < _loc7_)
         {
            _loc6_ = param1.getChildAt(_loc8_);
            if(_loc6_ == null || _loc6_.totalFrames < 10)
            {
               throw new Error("构造艺术数字失败，子元件必须为10帧MovieClip");
            }
            _loc5_.push(_loc6_);
            _loc8_++;
         }
         _loc5_.sortOn("x",Array.NUMERIC);
         var _loc9_:String = param2.toString();
         if(_loc9_.length > _loc7_)
         {
            _loc10_ = _loc9_.length - _loc7_;
            this.addCloneMc2Container(param1,_loc5_,_loc10_);
            _loc7_ = param1.numChildren;
         }
         _loc8_ = 1;
         while(_loc8_ <= _loc7_)
         {
            _loc11_ = _loc7_ - _loc8_;
            _loc6_ = _loc5_[_loc11_];
            _loc6_.visible = true;
            _loc11_ = _loc9_.length - _loc8_;
            if(_loc11_ >= 0)
            {
               _loc12_ = parseInt(_loc9_.charAt(_loc11_));
               if(_loc6_ is BitmapMovieClip)
               {
                  _loc6_.gotoAndStop(_loc12_ + 1);
               }
               else
               {
                  _loc6_.gotoAndStop(_loc12_ + 1);
               }
            }
            else
            {
               _loc6_.gotoAndStop(1);
            }
            _loc8_++;
         }
         if(param3)
         {
            _loc13_ = _loc7_ - _loc9_.length;
            _loc14_ = 0;
            while(_loc14_ < _loc13_)
            {
               _loc5_[_loc14_].visible = false;
               _loc14_++;
            }
         }
         if(param3 && param4)
         {
            _loc15_ = Number(_loc5_[0].width);
            _loc16_ = param1.width;
            _loc17_ = 0;
            _loc18_ = this._container2xArr[param1];
            if(_loc18_ == null)
            {
               this.recordInitX(param1,_loc5_);
            }
            _loc18_ = this._container2xArr[param1];
            this.resetPos(_loc18_,_loc5_);
            if(_loc5_.length > 1)
            {
               _loc17_ = (_loc5_[_loc5_.length - 1].x - _loc18_[0]) / (_loc5_.length - 1) - _loc15_;
            }
            _loc19_ = Number(_loc18_[0]);
            _loc20_ = _loc9_.length * _loc15_ + _loc17_ * (_loc9_.length - 1);
            _loc21_ = _loc7_ * _loc15_ + _loc17_ * (_loc9_.length - 1);
            _loc22_ = (_loc20_ - _loc21_) / 2;
            _loc23_ = 0;
            while(_loc23_ < _loc5_.length)
            {
               _loc5_[_loc23_].x += _loc22_;
               _loc23_++;
            }
         }
      }
      
      private function addCloneMc2Container(param1:DisplayObjectContainer, param2:Array, param3:int) : void
      {
         var _loc11_:BitmapMovieClip = null;
         var _loc4_:Number = Number(param2[0].width);
         var _loc5_:Number = param1.width;
         var _loc6_:Number = 0;
         var _loc7_:* = param2[0];
         if(param2.length > 1)
         {
            _loc6_ = (param2[param2.length - 1].x - param2[0].x) / (param2.length - 1) - _loc4_;
         }
         var _loc8_:Point = new Point(_loc7_.x,_loc7_.y);
         var _loc9_:int = param2.length - 1;
         var _loc10_:int = 0;
         while(_loc10_ < param3)
         {
            _loc11_ = this.cloneMc(_loc7_);
            _loc11_.x = _loc8_.x + (_loc6_ + _loc4_) * (_loc10_ + 1 + _loc9_);
            _loc11_.y = _loc8_.y;
            param2.push(_loc11_);
            param1.addChild(_loc11_);
            _loc10_++;
         }
         _loc7_.x = _loc8_.x;
         _loc7_.y = _loc8_.y;
         param1.addChild(_loc7_);
      }
      
      private function cloneMc(param1:MovieClip) : BitmapMovieClip
      {
         var _loc2_:BitmapMovieClip = new BitmapMovieClip(param1,PixelSnapping.AUTO,false,true);
         _loc2_.addEventListener(Event.REMOVED_FROM_STAGE,this.onBitmapMovieClipRemoveFromStage);
         return _loc2_;
      }
      
      private function onBitmapMovieClipRemoveFromStage(param1:Event) : void
      {
         var _loc2_:BitmapMovieClip = BitmapMovieClip(param1.currentTarget);
         _loc2_.dispose();
         _loc2_.removeEventListener(Event.REMOVED_FROM_STAGE,this.onBitmapMovieClipRemoveFromStage);
      }
      
      private function recordInitX(param1:DisplayObjectContainer, param2:Array) : void
      {
         var _loc5_:* = undefined;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            _loc5_ = param2[_loc4_];
            _loc3_[_loc4_] = _loc5_.x;
            _loc4_++;
         }
         param1.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this._container2xArr[param1] = _loc3_;
      }
      
      private function resetPos(param1:Array, param2:Array) : void
      {
         var _loc4_:* = undefined;
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            _loc4_ = param2[_loc3_];
            _loc4_.x = param1[_loc3_];
            _loc3_++;
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         var _loc2_:DisplayObjectContainer = DisplayObjectContainer(param1.currentTarget);
         _loc2_.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         delete this._container2xArr[_loc2_];
      }
   }
}

