// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.UIPackage;
   import com.greensock.loading.display.ContentDisplay;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.PixelSnapping;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   
   public class DisplayUtil extends Dictionary
   {
      
      private static const RED_DOT:String = "red_dot";
      
      public static const BTN_EFFECT:* = "BTN_EFFECT";
      
      public function DisplayUtil()
      {
         super();
      }
      
      public static function replace(param1:DisplayObject, param2:DisplayObject) : Boolean
      {
         if(param1.parent == null || !param1.parent.contains(param1))
         {
            return false;
         }
         param2.x = param1.x;
         param2.y = param1.y;
         param2.width = param1.width;
         param2.height = param1.height;
         param1.parent.addChildAt(param2,param1.parent.getChildIndex(param1));
         param1.parent.removeChild(param1);
         return true;
      }
      
      public static function removeChildByName(param1:*, param2:String, param3:Boolean = true) : void
      {
         var _loc4_:* = undefined;
         if(param1 == null)
         {
            return;
         }
         if(param1 is GComponent)
         {
            _loc4_ = GComponent(param1).getChild(param2);
            if(_loc4_ != null)
            {
               GComponent(param1).removeChild(_loc4_,param3);
            }
         }
         else
         {
            _loc4_ = param1.getChildByName(param2);
            if(_loc4_ != null)
            {
               param1.removeChild(_loc4_);
            }
         }
      }
      
      public static function getChildByName(param1:DisplayObjectContainer, param2:String) : DisplayObject
      {
         var _loc5_:DisplayObject = null;
         var _loc6_:DisplayObject = null;
         var _loc3_:int = param1.numChildren;
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = param1.getChildAt(_loc4_) as DisplayObject;
            if(_loc5_ != null)
            {
               if(_loc5_.name == param2)
               {
                  return _loc5_;
               }
               if(_loc5_ is DisplayObjectContainer)
               {
                  _loc6_ = getChildByName(_loc5_ as DisplayObjectContainer,param2);
                  if(_loc6_ != null)
                  {
                     return _loc6_;
                  }
               }
            }
            _loc4_++;
         }
         return null;
      }
      
      public static function replaceAsBitmap(param1:DisplayObject, param2:Boolean = false, param3:Boolean = true) : Bitmap
      {
         var _loc4_:DisplayObjectContainer = param1.parent;
         if(_loc4_ == null || !_loc4_.contains(param1))
         {
            throw new Error("待缓存的元件不在显示列表中");
         }
         if(param2)
         {
            toSpecialFrame(param1);
         }
         var _loc5_:int = _loc4_.getChildIndex(param1);
         var _loc6_:Number = param1.x;
         var _loc7_:Number = param1.y;
         var _loc8_:Bitmap = cacheAsBitmap(param1,param2,param3);
         if(_loc8_ == null)
         {
            return null;
         }
         _loc8_.name = param1.name;
         _loc8_.x += param1.x;
         _loc8_.y += param1.y;
         _loc4_.addChildAt(_loc8_,_loc5_);
         DisplayUtil.stopAndRemove(param1);
         return _loc8_;
      }
      
      public static function cacheAsBitmap(param1:DisplayObject, param2:Boolean = false, param3:Boolean = true) : Bitmap
      {
         var _loc10_:Bitmap = null;
         var _loc11_:Rectangle = null;
         var _loc12_:Matrix = null;
         var _loc13_:BitmapData = null;
         if(param2)
         {
            toSpecialFrame(param1);
         }
         var _loc4_:int = 0;
         var _loc5_:DisplayObjectContainer = null;
         if(param1.parent != null)
         {
            _loc5_ = param1.parent;
            _loc4_ = _loc5_.getChildIndex(param1);
         }
         setEvent(param1,false);
         var _loc6_:Number = param1.x;
         var _loc7_:Number = param1.y;
         param1.x = param1.y = 0;
         var _loc8_:Sprite = new Sprite();
         _loc8_.addChild(param1);
         var _loc9_:Rectangle = param1.getBounds(_loc8_);
         if(_loc9_.width > 0 && _loc9_.height > 0)
         {
            _loc11_ = new Rectangle();
            _loc11_.x = int(_loc9_.x);
            _loc11_.y = int(_loc9_.y);
            _loc11_.width = Number(_loc9_.width + _loc9_.x - Number(_loc11_.x));
            _loc11_.height = Number(_loc9_.height + _loc9_.y - Number(_loc11_.y));
            _loc12_ = new Matrix();
            _loc12_.translate(-_loc11_.x,-_loc11_.y);
            _loc13_ = new BitmapData(getMipmapValue(_loc11_.width + 1),getMipmapValue(_loc11_.height + 1),true,0);
            _loc13_.draw(_loc8_,_loc12_);
            _loc10_ = new Bitmap(_loc13_,PixelSnapping.AUTO,param3);
            _loc10_.x = _loc9_.x;
            _loc10_.y = _loc9_.y;
         }
         param1.x = _loc6_;
         param1.y = _loc7_;
         if(_loc5_ != null)
         {
            _loc5_.addChildAt(param1,_loc4_);
         }
         setEvent(param1,true);
         return _loc10_;
      }
      
      public static function toSpecialFrame(param1:DisplayObject, param2:int = 4) : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(param1 is MovieClip)
         {
            _loc3_ = param1 as MovieClip;
            switch(param2)
            {
               case 1:
                  _loc3_.gotoAndPlay(1);
                  break;
               case 2:
                  _loc3_.gotoAndStop(1);
                  break;
               case 3:
                  _loc3_.gotoAndPlay(_loc3_.totalFrames);
                  break;
               case 4:
                  _loc3_.gotoAndStop(_loc3_.totalFrames);
            }
         }
         if(param1 is DisplayObjectContainer)
         {
            _loc4_ = 0;
            _loc5_ = DisplayObjectContainer(param1).numChildren;
            while(_loc4_ < _loc5_)
            {
               toSpecialFrame(DisplayObjectContainer(param1).getChildAt(_loc4_),param2);
               _loc4_++;
            }
         }
         else if(param1 is SimpleButton)
         {
            if(SimpleButton(param1).upState is DisplayObjectContainer)
            {
               toSpecialFrame(SimpleButton(param1).upState,param2);
            }
            if(SimpleButton(param1).downState is DisplayObjectContainer)
            {
               toSpecialFrame(SimpleButton(param1).downState,param2);
            }
            if(SimpleButton(param1).overState is DisplayObjectContainer)
            {
               toSpecialFrame(SimpleButton(param1).overState,param2);
            }
            if(SimpleButton(param1).hitTestState is DisplayObjectContainer)
            {
               toSpecialFrame(SimpleButton(param1).hitTestState,param2);
            }
         }
      }
      
      public static function cloneAsBitmap(param1:DisplayObject) : Bitmap
      {
         var _loc6_:Bitmap = null;
         var _loc7_:Rectangle = null;
         var _loc8_:Matrix = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:BitmapData = null;
         if(param1 == null)
         {
            throw new Error("被克隆的元件不能为空。");
         }
         var _loc2_:GObject = GObject.cast(param1);
         var _loc3_:Number = param1.x;
         var _loc4_:Number = param1.y;
         param1.x = param1.y = 0;
         var _loc5_:Rectangle = param1.getBounds(param1);
         if(_loc5_.width > 0 && _loc5_.height > 0)
         {
            _loc7_ = new Rectangle();
            _loc7_.x = int(_loc5_.x);
            _loc7_.y = int(_loc5_.y);
            _loc7_.width = Number(_loc5_.width + _loc5_.x - Number(_loc7_.x)) * (Boolean(_loc2_) ? _loc2_.scaleX : 1);
            _loc7_.height = Number(_loc5_.height + _loc5_.y - Number(_loc7_.y)) * (Boolean(_loc2_) ? _loc2_.scaleY : 1);
            _loc8_ = new Matrix();
            _loc8_.translate(-_loc7_.x,-_loc7_.y);
            _loc8_.scale(param1.scaleX,param1.scaleY);
            _loc9_ = getMipmapValue(_loc7_.width + 1);
            _loc10_ = getMipmapValue(_loc7_.height + 1);
            _loc11_ = new BitmapData(_loc9_,_loc10_,true,0);
            _loc11_.draw(param1,_loc8_);
            _loc6_ = new Bitmap(_loc11_,PixelSnapping.AUTO,false);
            _loc6_.x = _loc5_.x * (Boolean(_loc2_) ? _loc2_.scaleX : 1);
            _loc6_.y = _loc5_.y * (Boolean(_loc2_) ? _loc2_.scaleY : 1);
         }
         param1.x = _loc3_;
         param1.y = _loc4_;
         return _loc6_;
      }
      
      public static function replaceAsBitmapMovieClip(param1:MovieClip, param2:Boolean = true) : BitmapMovieClip
      {
         var mcp:DisplayObjectContainer;
         var index:int;
         var bmmc:BitmapMovieClip = null;
         var onRemove:Function = null;
         var mc:MovieClip = param1;
         var autoRemoveDispose:Boolean = param2;
         if(mc == null)
         {
            return null;
         }
         mcp = mc.parent;
         index = -1;
         if(null != mcp)
         {
            index = mcp.getChildIndex(mc);
         }
         bmmc = new BitmapMovieClip(mc);
         if(-1 != index)
         {
            mcp.addChildAt(bmmc,index);
            bmmc.gotoAndPlay(1);
         }
         if(autoRemoveDispose)
         {
            onRemove = function(param1:Event):void
            {
               bmmc.removeEventListener(Event.REMOVED_FROM_STAGE,onRemove);
               bmmc.dispose();
            };
            bmmc.addEventListener(Event.REMOVED_FROM_STAGE,onRemove);
         }
         return bmmc;
      }
      
      public static function getActualBounds(param1:DisplayObject) : Rectangle
      {
         var _loc6_:Sprite = null;
         setEvent(param1,false);
         var _loc2_:Boolean = true;
         if(param1.parent == null)
         {
            _loc2_ = false;
            _loc6_ = new Sprite();
            _loc6_.addChild(param1);
         }
         var _loc3_:Number = param1.x;
         var _loc4_:Number = param1.y;
         param1.x = 0;
         param1.y = 0;
         var _loc5_:Rectangle = param1.getBounds(param1.parent);
         if(!_loc2_)
         {
            param1.parent.removeChild(param1);
         }
         setEvent(param1,true);
         param1.x = _loc3_;
         param1.y = _loc4_;
         return _loc5_;
      }
      
      public static function applyGray(param1:*) : void
      {
         var _loc2_:Array = null;
         if(param1 is GObject)
         {
            GObject(param1).grayed = true;
         }
         else
         {
            _loc2_ = new Array();
            _loc2_ = _loc2_.concat([0.3086,0.6094,0.082,0,0]);
            _loc2_ = _loc2_.concat([0.3086,0.6094,0.082,0,0]);
            _loc2_ = _loc2_.concat([0.3086,0.6094,0.082,0,0]);
            _loc2_ = _loc2_.concat([0,0,0,1,0]);
            applyFilter(param1,_loc2_);
         }
      }
      
      public static function getOptionColor(param1:Boolean) : String
      {
         return param1 ? "#2DBDD7" : "#ff0000";
      }
      
      public static function setBrightHalf(param1:DisplayObject) : void
      {
         var _loc2_:Array = new Array();
         _loc2_ = _loc2_.concat([1,0,0,0,-100]);
         _loc2_ = _loc2_.concat([0,1,0,0,-100]);
         _loc2_ = _loc2_.concat([0,0,1,0,-100]);
         _loc2_ = _loc2_.concat([0,0,0,1,0]);
         applyFilter(param1,_loc2_);
      }
      
      public static function clearFilters(param1:*) : void
      {
         if(param1 is GObject)
         {
            GObject(param1).grayed = false;
         }
         param1.filters = null;
      }
      
      public static function getColor(param1:DisplayObject, param2:uint = 0, param3:uint = 0, param4:Boolean = false) : uint
      {
         var _loc5_:BitmapData = new BitmapData(param1.width,param1.height);
         _loc5_.draw(param1);
         var _loc6_:uint = !param4 ? _loc5_.getPixel(int(param2),int(param3)) : _loc5_.getPixel32(int(param2),int(param3));
         _loc5_.dispose();
         return _loc6_;
      }
      
      public static function localToLocal(param1:DisplayObject, param2:DisplayObject, param3:Point = null) : Point
      {
         if(param3 == null)
         {
            param3 = new Point(0,0);
         }
         if(param1 == null || param2 == null)
         {
            return null;
         }
         param3 = param1.localToGlobal(param3);
         return param2.globalToLocal(param3);
      }
      
      public static function align(param1:DisplayObject, param2:Rectangle = null, param3:int = 4, param4:Point = null) : void
      {
         if(param3 == AlignType.NONE)
         {
            return;
         }
         if(param2 == null)
         {
            param2 = new Rectangle(0,0,960,560);
         }
         if(Boolean(param4))
         {
            param2.offsetPoint(param4);
         }
         var _loc5_:* = param1.getRect(param1);
         var _loc6_:* = param2.width - param1.width;
         var _loc7_:* = param2.height - param1.height;
         switch(param3)
         {
            case AlignType.TOP_LEFT:
               param1.x = param2.x;
               param1.y = param2.y;
               break;
            case AlignType.TOP_CENTER:
               param1.x = param2.x + (_loc6_ >> 1) - _loc5_.x;
               param1.y = param2.y;
               break;
            case AlignType.TOP_RIGHT:
               param1.x = param2.x + _loc6_ - _loc5_.x;
               param1.y = param2.y;
               break;
            case AlignType.MIDDLE_LEFT:
               param1.x = param2.x;
               param1.y = param2.y + (_loc7_ >> 1) - _loc5_.x;
               break;
            case AlignType.MIDDLE_CENTER:
               param1.x = param2.x + (_loc6_ >> 1) - _loc5_.x;
               param1.y = param2.y + (_loc7_ >> 1) - _loc5_.y;
               break;
            case AlignType.MIDDLE_RIGHT:
               param1.x = param2.x + _loc6_ - _loc5_.x;
               param1.y = param2.y + (_loc7_ >> 1) - _loc5_.y;
               break;
            case AlignType.BOTTOM_LEFT:
               param1.x = param2.x;
               param1.y = param2.y + _loc7_ - _loc5_.y;
               break;
            case AlignType.BOTTOM_CENTER:
               param1.x = param2.x + (_loc6_ >> 1) - _loc5_.x;
               param1.y = param2.y + _loc7_ - _loc5_.y;
               break;
            case AlignType.BOTTOM_RIGHT:
               param1.x = param2.x + _loc6_ - _loc5_.x;
               param1.y = param2.y + _loc7_ - _loc5_.y;
         }
      }
      
      public static function stop(param1:DisplayObject) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1 is ContentDisplay)
         {
            return;
         }
         if(param1 is MovieClip)
         {
            MovieClip(param1).stop();
         }
         if(param1 is DisplayObjectContainer)
         {
            _loc2_ = 0;
            _loc3_ = DisplayObjectContainer(param1).numChildren;
            while(_loc2_ < _loc3_)
            {
               stop(DisplayObjectContainer(param1).getChildAt(_loc2_));
               _loc2_++;
            }
         }
         else if(param1 is SimpleButton)
         {
            if(SimpleButton(param1).upState is DisplayObjectContainer)
            {
               stop(SimpleButton(param1).upState);
            }
            if(SimpleButton(param1).downState is DisplayObjectContainer)
            {
               stop(SimpleButton(param1).downState);
            }
            if(SimpleButton(param1).overState is DisplayObjectContainer)
            {
               stop(SimpleButton(param1).overState);
            }
            if(SimpleButton(param1).hitTestState is DisplayObjectContainer)
            {
               stop(SimpleButton(param1).hitTestState);
            }
         }
      }
      
      public static function play(param1:DisplayObject) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1 is MovieClip)
         {
            MovieClip(param1).play();
         }
         if(param1 is DisplayObjectContainer)
         {
            _loc2_ = 0;
            _loc3_ = DisplayObjectContainer(param1).numChildren;
            while(_loc2_ < _loc3_)
            {
               play(DisplayObjectContainer(param1).getChildAt(_loc2_));
               _loc2_++;
            }
         }
         else if(param1 is SimpleButton)
         {
            if(SimpleButton(param1).upState is DisplayObjectContainer)
            {
               play(SimpleButton(param1).upState);
            }
            if(SimpleButton(param1).downState is DisplayObjectContainer)
            {
               play(SimpleButton(param1).downState);
            }
            if(SimpleButton(param1).overState is DisplayObjectContainer)
            {
               play(SimpleButton(param1).overState);
            }
            if(SimpleButton(param1).hitTestState is DisplayObjectContainer)
            {
               play(SimpleButton(param1).hitTestState);
            }
         }
      }
      
      public static function stopAndRemove(param1:*, param2:Boolean = true) : Boolean
      {
         var _loc3_:DisplayObjectContainer = null;
         var _loc4_:int = 0;
         if(param1 == null)
         {
            return false;
         }
         if(param1 is DisplayObject)
         {
            stop(param1);
            if(param1.parent != null)
            {
               _loc3_ = DisplayObject(param1).parent;
               _loc3_.removeChild(param1);
               return true;
            }
         }
         else if(param1 is GObject)
         {
            if(param1 != null && param1.displayObject != null)
            {
               _loc4_ = 0;
               while(_loc4_ < param1.displayObject.numChildren)
               {
                  DisplayUtil.stop(param1.displayObject.getChildAt(_loc4_) as DisplayObject);
                  _loc4_++;
               }
            }
            if(Boolean(GObject(param1).parent))
            {
               GObject(param1).parent.removeChild(param1,param2);
            }
            return true;
         }
         return false;
      }
      
      public static function expScaleDisplay(param1:GComponent, param2:Number = 0, param3:Number = 0) : void
      {
         var _loc4_:Number = NaN;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         if(param2 > 0 || param3 > 0)
         {
            if(param1.width < param2 && param1.height < param3)
            {
               return;
            }
            if(param2 <= 0)
            {
               _loc4_ = param3 / param1.height * param1.scaleY;
            }
            else if(param3 <= 0)
            {
               _loc4_ = param2 / param1.width * param1.scaleX;
            }
            else
            {
               _loc5_ = param2 / param1.width * param1.scaleX;
               _loc6_ = param3 / param1.height * param1.scaleY;
               _loc4_ = Math.min(_loc5_,_loc6_);
            }
            param1.scaleX = _loc4_;
            param1.scaleY = _loc4_;
         }
      }
      
      public static function middleDisplayG(param1:GObject, param2:Number, param3:Number) : void
      {
         if(Boolean(param2) && param2 > 0)
         {
            param1.x = param2 - param1.actualWidth >> 1;
         }
         if(Boolean(param3) && param3 > 0)
         {
            param1.y = param3 - param1.actualHeight >> 1;
         }
      }
      
      public static function scaleDisplay(param1:DisplayObject, param2:Number = 0, param3:Number = 0, param4:Boolean = false) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Rectangle = null;
         if(param4)
         {
            _loc10_ = getVisibleBounds(param1);
            _loc5_ = _loc10_.width;
            _loc6_ = _loc10_.height;
         }
         else
         {
            _loc5_ = param1.width;
            _loc6_ = param1.height;
         }
         var _loc7_:Number = param2 / _loc5_ * param1.scaleX;
         var _loc8_:Number = param3 / _loc6_ * param1.scaleY;
         if(param2 > 0 && param3 > 0)
         {
            _loc9_ = _loc7_ < _loc8_ ? _loc7_ : _loc8_;
         }
         else if(param2 > 0)
         {
            _loc9_ = _loc7_;
         }
         else
         {
            if(param3 <= 0)
            {
               return;
            }
            _loc9_ = _loc8_;
         }
         param1.scaleX = _loc9_;
         param1.scaleY = _loc9_;
      }
      
      public static function middleDisplay(param1:DisplayObject, param2:Number, param3:Number) : void
      {
         param1.x = 0;
         param1.y = 0;
         var _loc4_:Rectangle = param1.getBounds(param1.parent);
         var _loc5_:Number = 0 - _loc4_.x;
         var _loc6_:Number = 0 - _loc4_.y;
         param1.x = (param2 - param1.width) / 2 + _loc5_;
         param1.y = (param3 - param1.height) / 2 + _loc6_;
      }
      
      public static function leftUpDisplay(param1:DisplayObject) : void
      {
         param1.x = 0;
         param1.y = 0;
         var _loc2_:Rectangle = param1.getBounds(param1.parent);
         var _loc3_:Number = 0 - _loc2_.x;
         var _loc4_:Number = 0 - _loc2_.y;
         param1.x = _loc3_;
         param1.y = _loc4_;
      }
      
      public static function setCenter(param1:Number, param2:Number, param3:DisplayObject, param4:int = 0) : void
      {
         var _loc5_:Number = param1 / param3.width;
         var _loc6_:Number = param2 / param3.height;
         if(_loc5_ < _loc6_)
         {
            param3.scaleX = _loc5_;
            param3.scaleY = _loc5_;
            param3.x = param4;
            param3.y = param4 + (param2 - param3.height) / 2;
         }
         else
         {
            param3.scaleY = _loc6_;
            param3.scaleX = _loc6_;
            param3.x = param4 + (param1 - param3.width) / 2;
            param3.y = param4;
         }
      }
      
      public static function getMipmapValue(param1:int) : int
      {
         var _loc2_:* = param1 % 4;
         if(_loc2_ == 0)
         {
            return param1;
         }
         return param1 + (4 - _loc2_);
      }
      
      public static function applyAvatarGlow(param1:DisplayObject) : void
      {
         var _loc2_:Number = 0;
         var _loc3_:Number = 1;
         var _loc4_:Number = 1.2;
         var _loc5_:Number = 1.2;
         var _loc6_:Number = 2;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc9_:Number = BitmapFilterQuality.MEDIUM;
         var _loc10_:GlowFilter = new GlowFilter(_loc2_,_loc3_,_loc4_,_loc5_,_loc6_,_loc9_,_loc7_,_loc8_);
         var _loc11_:Array = new Array();
         _loc11_.push(_loc10_);
         param1.filters = _loc11_;
      }
      
      public static function alignDisplay(param1:DisplayObject, param2:DisplayObject, param3:String, param4:Boolean = false) : void
      {
         if(null == param1 || null == param2)
         {
            return;
         }
         var _loc5_:Number = param1.x;
         var _loc6_:Number = param1.y;
         var _loc7_:DisplayObject = param1;
         var _loc8_:DisplayObject = param2;
         var _loc9_:String = param3.charAt(1);
         var _loc10_:String = param3.charAt(0);
         var _loc11_:Rectangle = getActualBounds(_loc8_);
         var _loc12_:Rectangle = getActualBounds(_loc7_);
         if(param4)
         {
            if("012".indexOf(_loc9_) != -1)
            {
               _loc7_.x = getAlignXBaseStage(_loc12_,_loc9_) - _loc12_.x;
            }
            if("012".indexOf(_loc10_) != -1)
            {
               _loc7_.y = getAlignYBaseStage(_loc12_,_loc10_) - _loc12_.y;
            }
         }
         else
         {
            if("012".indexOf(_loc9_) != -1)
            {
               _loc7_.x = getAlignX(_loc12_,_loc11_,_loc9_) - _loc12_.x;
            }
            if("012".indexOf(_loc10_) != -1)
            {
               _loc7_.y = getAlignY(_loc12_,_loc11_,_loc10_) - _loc12_.y;
            }
         }
      }
      
      public static function adjustTargetByPoint(param1:Point, param2:Point, param3:DisplayObject, param4:* = 960, param5:* = 560) : void
      {
         var _loc6_:Sprite = new Sprite();
         _loc6_.x = param1.x;
         _loc6_.y = param1.y;
         _loc6_.graphics.drawRect(0,0,param2.x,param2.y);
         adjustTargetPosition(_loc6_,param3,param4,param5);
         if(param3.x < param1.x)
         {
            param3.x -= param2.x;
         }
      }
      
      public static function adjustTargetPosition(param1:InteractiveObject, param2:DisplayObject, param3:* = 960, param4:* = 560) : void
      {
         var _loc5_:Rectangle = param1.getBounds(param1);
         var _loc6_:Point = new Point((_loc5_.left + _loc5_.right) / 2,(_loc5_.top + _loc5_.bottom) / 2);
         var _loc7_:Point = param1.localToGlobal(_loc5_.topLeft);
         var _loc8_:Point = param1.localToGlobal(_loc6_);
         var _loc9_:Rectangle = param2.getBounds(param2);
         var _loc10_:int = param1.width;
         var _loc11_:int = param2.width;
         var _loc12_:int = param1.height;
         var _loc13_:int = param2.height;
         if(_loc8_.x >= param3 / 2)
         {
            param2.x = _loc7_.x - _loc9_.width - _loc9_.x;
         }
         else
         {
            param2.x = _loc7_.x + _loc5_.width;
         }
         param2.y = _loc8_.y - _loc9_.height / 2;
      }
      
      public static function setMouseEnabled(param1:*, param2:Boolean, param3:Boolean) : *
      {
         param1.mouseEnabled = param2;
         param1.mouseChildren = param2;
      }
      
      private static function getAlignYBaseStage(param1:Rectangle, param2:String) : Number
      {
         switch(param2)
         {
            case "0":
               return 0;
            case "1":
               return -param1.height / 2;
            case "2":
               return -param1.height;
            default:
               return 0;
         }
      }
      
      private static function getAlignXBaseStage(param1:Rectangle, param2:String) : Number
      {
         switch(param2)
         {
            case "0":
               return 0;
            case "1":
               return -param1.width / 2;
            case "2":
               return -param1.width;
            default:
               return 0;
         }
      }
      
      private static function getAlignX(param1:Rectangle, param2:Rectangle, param3:String) : Number
      {
         switch(param3)
         {
            case "0":
               return param2.x;
            case "1":
               return param2.x + (param2.width - param1.width) / 2;
            case "2":
               return param2.x + param2.width - param1.width;
            default:
               return 0;
         }
      }
      
      private static function getAlignY(param1:Rectangle, param2:Rectangle, param3:String) : Number
      {
         switch(param3)
         {
            case "0":
               return param2.y;
            case "1":
               return param2.y + (param2.height - param1.height) / 2;
            case "2":
               return param2.y + param2.height - param1.height;
            default:
               return 0;
         }
      }
      
      private static function setEvent(param1:DisplayObject, param2:Boolean) : void
      {
         if(param2)
         {
            param1.removeEventListener(Event.ADDED,onChangedByAddAndRemove,false);
            param1.removeEventListener(Event.REMOVED,onChangedByAddAndRemove,false);
            param1.removeEventListener(Event.ADDED_TO_STAGE,onChangedByAddAndRemove,false);
            param1.removeEventListener(Event.REMOVED_FROM_STAGE,onChangedByAddAndRemove,false);
         }
         else
         {
            param1.addEventListener(Event.ADDED,onChangedByAddAndRemove,false,uint.MAX_VALUE);
            param1.addEventListener(Event.REMOVED,onChangedByAddAndRemove,false,uint.MAX_VALUE);
            param1.addEventListener(Event.ADDED_TO_STAGE,onChangedByAddAndRemove,false,uint.MAX_VALUE);
            param1.addEventListener(Event.REMOVED_FROM_STAGE,onChangedByAddAndRemove,false,uint.MAX_VALUE);
         }
      }
      
      private static function applyFilter(param1:DisplayObject, param2:Array) : void
      {
         var _loc3_:ColorMatrixFilter = new ColorMatrixFilter(param2);
         var _loc4_:Array = new Array();
         _loc4_.push(_loc3_);
         param1.filters = _loc4_;
      }
      
      private static function onChangedByAddAndRemove(param1:Event) : void
      {
         param1.stopImmediatePropagation();
         param1.stopPropagation();
      }
      
      public static function updateTxtField(param1:String, param2:*, param3:Sprite) : void
      {
         var _loc4_:TextField = param3.getChildByName(param1) as TextField;
         if(_loc4_ != null)
         {
            _loc4_.text = "" + param2;
         }
      }
      
      public static function updateHtmlTxtField(param1:String, param2:String, param3:Sprite) : void
      {
         var _loc4_:TextField = param3.getChildByName(param1) as TextField;
         if(_loc4_ != null)
         {
            _loc4_.htmlText = param2;
         }
      }
      
      public static function clearContainer(param1:*, param2:Boolean = true) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         if(param1 is GComponent)
         {
            GComponent(param1).removeChildren(0,-1,param2);
            return true;
         }
         while(param1.numChildren > 0)
         {
            DisplayUtil.stopAndRemove(param1.getChildAt(0));
         }
         return true;
      }
      
      public static function playMcMovie(param1:MovieClip, param2:Function = null) : void
      {
         var res:MovieClip = param1;
         var callback:Function = param2;
         res.addFrameScript(res.totalFrames - 1,null);
         res.addFrameScript(res.totalFrames - 1,function():*
         {
            res.stop();
            if(callback != null)
            {
               callback.apply();
            }
         });
      }
      
      public static function playSubMcMovie(param1:MovieClip, param2:int = 1, param3:Function = null) : void
      {
         param1.gotoAndStop(param2);
         var _loc4_:MovieClip = param1.getChildAt(0) as MovieClip;
         playMcMovie(_loc4_,param3);
      }
      
      public static function getVisibleBounds(param1:DisplayObject) : Rectangle
      {
         var _loc2_:Matrix = new Matrix();
         _loc2_.tx = -param1.getBounds(null).x;
         _loc2_.ty = -param1.getBounds(null).y;
         var _loc3_:BitmapData = new BitmapData(param1.width,param1.height,true,0);
         _loc3_.draw(param1,_loc2_);
         var _loc4_:Rectangle = _loc3_.getColorBoundsRect(4294967295,0,false);
         _loc3_.dispose();
         return _loc4_;
      }
      
      public static function adaptViewSize(param1:DisplayObject, param2:Number) : void
      {
         var _loc3_:Rectangle = DisplayUtil.getVisibleBounds(param1);
         var _loc4_:Rectangle = param1.getBounds(param1.parent);
         param1.scaleX = param1.scaleY = Math.min(param2 / _loc3_.width,param2 / _loc3_.height);
         if(param1.parent.width * param1.parent.height == 0)
         {
            param1.x = (param2 - param1.width) / 2;
            param1.y = (param2 - param1.height) / 2;
         }
         else
         {
            param1.x = param2 / 2 - (_loc3_.width / 2 + _loc4_.x + _loc3_.x) * param1.scaleX;
            param1.y = param2 / 2 - (_loc3_.height / 2 + _loc4_.y + _loc3_.y) * param1.scaleY;
         }
      }
      
      public static function setTextFieldMouseDisabled(param1:Sprite) : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:int = 0;
         while(_loc3_ < param1.numChildren)
         {
            _loc2_ = param1.getChildAt(_loc3_);
            if(_loc2_ is TextField)
            {
               TextField(_loc2_).mouseEnabled = false;
               TextField(_loc2_).mouseWheelEnabled = false;
            }
            else if(_loc2_ is Sprite)
            {
               setTextFieldMouseDisabled(_loc2_ as Sprite);
            }
            _loc3_++;
         }
      }
      
      public static function addRedDot(param1:GComponent, param2:Number = 0, param3:Number = 0) : void
      {
         var _loc4_:* = param1.getChild(DisplayUtil.RED_DOT) as GComponent;
         if(!_loc4_)
         {
            _loc4_ = UIPackage.createObject("aqcommonres/aqcommonres","icon_reddot");
            _loc4_.name = DisplayUtil.RED_DOT;
            _loc4_.setXY(param2,param3);
            param1.addChild(_loc4_);
         }
      }
      
      public static function removeRedDot(param1:GComponent) : void
      {
         var _loc2_:* = param1.getChild(DisplayUtil.RED_DOT) as GComponent;
         if(Boolean(_loc2_))
         {
            _loc2_.removeFromParent();
         }
      }
      
      public static function addEffect(param1:*) : void
      {
         var _loc2_:GComponent = param1.getChild(DisplayUtil.BTN_EFFECT) as GComponent;
         if(!_loc2_)
         {
            _loc2_ = UIPackage.createObject("aqcommonres/aqcommonres","icon_select_2") as GComponent;
            _loc2_.name = DisplayUtil.BTN_EFFECT;
            _loc2_.setPivot(0.5,0.5,true);
            _loc2_.setXY(param1.width >> 1,param1.height >> 1);
            _loc2_.touchable = false;
            param1.addChild(_loc2_);
            _loc2_.setSize(param1.width,param1.height);
         }
      }
      
      public static function removeEffect(param1:*) : void
      {
         var _loc2_:GComponent = param1.getChild(DisplayUtil.BTN_EFFECT) as GComponent;
         if(Boolean(_loc2_))
         {
            _loc2_.removeFromParent();
            _loc2_.dispose();
         }
      }
   }
}

