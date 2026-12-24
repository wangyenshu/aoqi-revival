// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import flash.events.Event;
   import flash.geom.Point;
   
   public class GScrollBar extends GComponent
   {
      
      private var _grip:GObject;
      
      private var _arrowButton1:GObject;
      
      private var _arrowButton2:GObject;
      
      private var _bar:GObject;
      
      private var _target:ScrollPane;
      
      private var _vertical:Boolean;
      
      private var _scrollPerc:Number;
      
      private var _fixedGripSize:Boolean;
      
      private var _dragOffset:Point;
      
      public function GScrollBar()
      {
         super();
         this._dragOffset = new Point();
         this._scrollPerc = 0;
      }
      
      public function setScrollPane(param1:ScrollPane, param2:Boolean) : void
      {
         this._target = param1;
         this._vertical = param2;
      }
      
      public function setDisplayPerc(param1:Number) : void
      {
         if(this._vertical)
         {
            if(!this._fixedGripSize)
            {
               this._grip.height = Math.floor(param1 * this._bar.height);
            }
            this._grip.y = this._bar.y + (this._bar.height - this._grip.height) * this._scrollPerc;
         }
         else
         {
            if(!this._fixedGripSize)
            {
               this._grip.width = Math.floor(param1 * this._bar.width);
            }
            this._grip.x = this._bar.x + (this._bar.width - this._grip.width) * this._scrollPerc;
         }
         this._grip.visible = param1 != 0 && param1 != 1;
      }
      
      public function setScrollPerc(param1:Number) : void
      {
         this._scrollPerc = param1;
         if(this._vertical)
         {
            this._grip.y = this._bar.y + (this._bar.height - this._grip.height) * this._scrollPerc;
         }
         else
         {
            this._grip.x = this._bar.x + (this._bar.width - this._grip.width) * this._scrollPerc;
         }
      }
      
      public function get minSize() : int
      {
         if(this._vertical)
         {
            return (this._arrowButton1 != null ? this._arrowButton1.height : 0) + (this._arrowButton2 != null ? this._arrowButton2.height : 0);
         }
         return (this._arrowButton1 != null ? this._arrowButton1.width : 0) + (this._arrowButton2 != null ? this._arrowButton2.width : 0);
      }
      
      public function get gripDragging() : Boolean
      {
         return Boolean(this._grip) && this._grip.isDown;
      }
      
      override protected function constructFromXML(param1:XML, param2:String) : void
      {
         super.constructFromXML(param1,param2);
         param1 = param1.ScrollBar[0];
         if(param1 != null)
         {
            this._fixedGripSize = param1.@fixedGripSize == "true";
         }
         this._grip = getChild("grip");
         if(!this._grip)
         {
            return;
         }
         this._bar = getChild("bar");
         if(!this._bar)
         {
            return;
         }
         this._arrowButton1 = getChild("arrow1");
         this._arrowButton2 = getChild("arrow2");
         this._grip.addEventListener(GTouchEvent.BEGIN,this.__gripMouseDown);
         this._grip.addEventListener(GTouchEvent.DRAG,this.__gripDragging);
         this._grip.addEventListener(GTouchEvent.END,this.__gripMouseUp);
         if(Boolean(this._arrowButton1))
         {
            this._arrowButton1.addEventListener(GTouchEvent.BEGIN,this.__arrowButton1Click);
         }
         if(Boolean(this._arrowButton2))
         {
            this._arrowButton2.addEventListener(GTouchEvent.BEGIN,this.__arrowButton2Click);
         }
         addEventListener(GTouchEvent.BEGIN,this.__barMouseDown);
      }
      
      private function __gripMouseDown(param1:GTouchEvent) : void
      {
         if(!this._bar)
         {
            return;
         }
         param1.stopPropagation();
         this._dragOffset = this.globalToLocal(param1.stageX,param1.stageY);
         this._dragOffset.x -= this._grip.x;
         this._dragOffset.y -= this._grip.y;
      }
      
      private function __gripMouseUp(param1:GTouchEvent) : void
      {
         this._target.updateScrollBarVisible();
      }
      
      private function __gripDragging(param1:GTouchEvent) : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc2_:Point = this.globalToLocal(param1.stageX,param1.stageY);
         if(this._vertical)
         {
            _loc3_ = _loc2_.y - this._dragOffset.y;
            _loc4_ = this._bar.height - this._grip.height;
            if(_loc4_ == 0)
            {
               this._target.setPercY(0,false);
            }
            else
            {
               this._target.setPercY((_loc3_ - this._bar.y) / _loc4_,false);
            }
         }
         else
         {
            _loc5_ = _loc2_.x - this._dragOffset.x;
            _loc4_ = this._bar.width - this._grip.width;
            if(_loc4_ == 0)
            {
               this._target.setPercX(0,false);
            }
            else
            {
               this._target.setPercX((_loc5_ - this._bar.x) / _loc4_,false);
            }
         }
      }
      
      private function __arrowButton1Click(param1:Event) : void
      {
         param1.stopPropagation();
         if(this._vertical)
         {
            this._target.scrollUp();
         }
         else
         {
            this._target.scrollLeft();
         }
      }
      
      private function __arrowButton2Click(param1:Event) : void
      {
         param1.stopPropagation();
         if(this._vertical)
         {
            this._target.scrollDown();
         }
         else
         {
            this._target.scrollRight();
         }
      }
      
      private function __barMouseDown(param1:GTouchEvent) : void
      {
         var _loc2_:Point = this._grip.globalToLocal(param1.stageX,param1.stageY);
         if(this._vertical)
         {
            if(_loc2_.y < 0)
            {
               this._target.scrollUp(4);
            }
            else
            {
               this._target.scrollDown(4);
            }
         }
         else if(_loc2_.x < 0)
         {
            this._target.scrollLeft(4);
         }
         else
         {
            this._target.scrollRight(4);
         }
      }
   }
}

