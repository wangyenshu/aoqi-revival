// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.guide
{
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GTextField;
   import flash.display.BlendMode;
   import flash.display.DisplayObjectContainer;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.common.helper.ActUtil;
   import mmo.loader.Loader;
   import mmo.loader.layer.LayerManager;
   
   public class GuidanceTips
   {
      
      private static const URL:String = "common/tips/tips.fui";
      
      private static const CLS:String = "GuidanceTips";
      
      private static const BUBBLE_CLS:String = "BubbleTips";
      
      private var _res:GComponent;
      
      private var _bubbleRes:GComponent;
      
      private var _clickCallback:Function;
      
      private var _grayBackground:Boolean;
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _grayLayer:Sprite;
      
      private var _lockScreen:Boolean;
      
      public function GuidanceTips()
      {
         super();
      }
      
      public function init(param1:Number, param2:Number, param3:Function, param4:Boolean, param5:Boolean, param6:String, param7:Boolean) : void
      {
         var x:Number = param1;
         var y:Number = param2;
         var clickCallback:Function = param3;
         var grayBackground:Boolean = param4;
         var bubble:Boolean = param5;
         var bubbleText:String = param6;
         var lockScreen:Boolean = param7;
         this._lockScreen = lockScreen;
         this._x = x;
         this._y = y;
         this._clickCallback = clickCallback;
         this._grayBackground = grayBackground;
         if(this._lockScreen)
         {
            ActUtil.lockScreen(true);
         }
         Loader.load(this.getUrl(),function():void
         {
            _res = Loader.createObject(getUrl(),getCls()).asCom;
            _res.setXY(_x,_y);
            var _loc1_:GButton = _res.getChild("btnClickLight") as GButton;
            if(_loc1_ != null)
            {
               _loc1_.addClickListener(onBtnClick);
            }
            addToLayer();
            if(_grayBackground)
            {
               createGrayBackground();
            }
            if(bubble)
            {
               loadBubble(bubbleText);
            }
         });
      }
      
      private function createGrayBackground() : void
      {
         var _loc14_:int = 0;
         var _loc1_:GButton = this._res.getChild("btnClickLight") as GButton;
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:Number = Number(_loc1_.width);
         var _loc3_:Number = _loc2_ / 2;
         var _loc4_:Point = new Point(this._res.displayObject.x,this._res.displayObject.y);
         var _loc5_:Number = Number(_loc1_.x);
         var _loc6_:Number = Number(_loc1_.y);
         var _loc7_:Number = _loc4_.x + _loc5_ + _loc3_;
         var _loc8_:Number = _loc4_.y + _loc6_ + _loc3_;
         this._grayLayer = new Sprite();
         var _loc9_:Number = 960;
         var _loc10_:Number = 560;
         var _loc11_:Shape = new Shape();
         _loc11_.graphics.beginFill(0,0.7);
         _loc11_.graphics.drawRect(0,0,_loc9_,_loc10_);
         _loc11_.graphics.endFill();
         this._grayLayer.addChild(_loc11_);
         var _loc12_:Shape = new Shape();
         _loc12_.graphics.beginFill(0,1);
         _loc12_.graphics.drawCircle(_loc7_,_loc8_,_loc3_);
         _loc12_.graphics.endFill();
         _loc12_.blendMode = BlendMode.ERASE;
         this._grayLayer.addChild(_loc12_);
         this._grayLayer.cacheAsBitmap = true;
         _loc11_.cacheAsBitmap = true;
         _loc12_.cacheAsBitmap = true;
         var _loc13_:DisplayObjectContainer = this._res.displayObject.parent;
         if(_loc13_ != null)
         {
            _loc14_ = _loc13_.getChildIndex(this._res.displayObject);
            _loc13_.addChildAt(this._grayLayer,_loc14_);
         }
      }
      
      private function loadBubble(param1:String) : void
      {
         var bubbleText:String = param1;
         Loader.load(this.getUrl(),function():void
         {
            var _loc2_:int = 0;
            _bubbleRes = Loader.createObject(getUrl(),BUBBLE_CLS).asCom;
            _bubbleRes.touchable = false;
            var _loc1_:GTextField = _bubbleRes.getChild("txtContent") as GTextField;
            if(_loc1_ != null && bubbleText != "")
            {
               _loc1_.text = bubbleText;
               _loc2_ = Math.max(Math.ceil(bubbleText.length / 8),2);
               _bubbleRes.height = 60 + (_loc2_ - 2) * 25;
            }
            if(_res != null && _bubbleRes != null)
            {
               _res.addChild(_bubbleRes);
            }
         });
      }
      
      private function addToLayer() : void
      {
         if(this._res != null)
         {
            if(LayerManager.getCurrentLayer() == LayerManager.BASE_LAYER)
            {
               LayerManager.getBaseTop().addChild(this._res.displayObject);
            }
            else if(LayerManager.getCurrentLayer() == LayerManager.FIGHTING_LAYER)
            {
               LayerManager.getFightingTop().addChild(this._res.displayObject);
            }
            else
            {
               LayerManager.getMovieLayer().addChild(this._res.displayObject);
            }
         }
      }
      
      private function onBtnClick(param1:*) : void
      {
         var _loc2_:GButton = this._res.getChild("btnClickLight") as GButton;
         if(_loc2_ != null)
         {
            _loc2_.removeClickListener(this.onBtnClick);
         }
         ActUtil.applyCallback(this._clickCallback);
         if(this._lockScreen)
         {
            ActUtil.lockScreen(false);
         }
      }
      
      public function close() : void
      {
         if(this._grayLayer != null)
         {
            if(this._grayLayer.parent != null)
            {
               this._grayLayer.parent.removeChild(this._grayLayer);
            }
            while(this._grayLayer.numChildren > 0)
            {
               this._grayLayer.removeChildAt(0);
            }
            this._grayLayer = null;
         }
         if(this._res != null)
         {
            if(this._res.displayObject.parent != null)
            {
               this._res.displayObject.parent.removeChild(this._res.displayObject);
            }
            this._res.dispose();
            this._res = null;
         }
         if(this._bubbleRes != null)
         {
            this._bubbleRes.dispose();
            this._bubbleRes = null;
         }
         this._clickCallback = null;
      }
      
      private function getUrl() : String
      {
         return URL;
      }
      
      private function getCls() : String
      {
         return CLS;
      }
   }
}

