// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.DragEvent;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class Window extends GComponent
   {
      
      private var _contentPane:GComponent;
      
      private var _modalWaitPane:GObject;
      
      private var _closeButton:GObject;
      
      private var _dragArea:GObject;
      
      private var _contentArea:GObject;
      
      private var _frame:GComponent;
      
      private var _modal:Boolean;
      
      private var _uiSources:Vector.<IUISource>;
      
      private var _inited:Boolean;
      
      private var _loading:Boolean;
      
      protected var _requestingCmd:int;
      
      public var bringToFontOnClick:Boolean;
      
      public function Window()
      {
         super();
         this.focusable = true;
         this._uiSources = new Vector.<IUISource>();
         this.bringToFontOnClick = UIConfig.bringWindowToFrontOnClick;
         displayObject.addEventListener(Event.ADDED_TO_STAGE,this.__onShown);
         displayObject.addEventListener(Event.REMOVED_FROM_STAGE,this.__onHidden);
         displayObject.addEventListener(MouseEvent.MOUSE_DOWN,this.__mouseDown,true);
      }
      
      public function addUISource(param1:IUISource) : void
      {
         this._uiSources.push(param1);
      }
      
      public function set contentPane(param1:GComponent) : void
      {
         if(this._contentPane != param1)
         {
            if(this._contentPane != null)
            {
               removeChild(this._contentPane);
            }
            this._contentPane = param1;
            if(this._contentPane != null)
            {
               addChild(this._contentPane);
               this.setSize(this._contentPane.width,this._contentPane.height);
               this._contentPane.addRelation(this,RelationType.Size);
               this._frame = this._contentPane.getChild("frame") as GComponent;
               if(this._frame != null)
               {
                  this.closeButton = this._frame.getChild("closeButton");
                  this.dragArea = this._frame.getChild("dragArea");
                  this.contentArea = this._frame.getChild("contentArea");
               }
            }
         }
      }
      
      public function get contentPane() : GComponent
      {
         return this._contentPane;
      }
      
      public function get frame() : GComponent
      {
         return this._frame;
      }
      
      public function get closeButton() : GObject
      {
         return this._closeButton;
      }
      
      public function set closeButton(param1:GObject) : void
      {
         if(this._closeButton != null)
         {
            this._closeButton.removeClickListener(this.closeEventHandler);
         }
         this._closeButton = param1;
         if(this._closeButton != null)
         {
            this._closeButton.addClickListener(this.closeEventHandler);
         }
      }
      
      public function get dragArea() : GObject
      {
         return this._dragArea;
      }
      
      public function set dragArea(param1:GObject) : void
      {
         if(this._dragArea != param1)
         {
            if(this._dragArea != null)
            {
               this._dragArea.draggable = false;
               this._dragArea.removeEventListener(DragEvent.DRAG_START,this.__dragStart);
            }
            this._dragArea = param1;
            if(this._dragArea != null)
            {
               if(this._dragArea is GGraph && GGraph(this._dragArea).displayObject == null)
               {
                  this._dragArea.asGraph.drawRect(0,0,0,0,0);
               }
               this._dragArea.draggable = true;
               this._dragArea.addEventListener(DragEvent.DRAG_START,this.__dragStart);
            }
         }
      }
      
      public function get contentArea() : GObject
      {
         return this._contentArea;
      }
      
      public function set contentArea(param1:GObject) : void
      {
         this._contentArea = param1;
      }
      
      public function show() : void
      {
         GRoot.inst.showWindow(this);
      }
      
      public function showOn(param1:GRoot) : void
      {
         param1.showWindow(this);
      }
      
      public function hide() : void
      {
         if(this.isShowing)
         {
            this.doHideAnimation();
         }
      }
      
      public function hideImmediately() : void
      {
         var _loc1_:GRoot = parent is GRoot ? GRoot(parent) : null;
         if(!_loc1_)
         {
            _loc1_ = GRoot.inst;
         }
         _loc1_.hideWindowImmediately(this);
      }
      
      public function centerOn(param1:GRoot, param2:Boolean = false) : void
      {
         this.setXY(int((param1.width - this.width) / 2),int((param1.height - this.height) / 2));
         if(param2)
         {
            this.addRelation(param1,RelationType.Center_Center);
            this.addRelation(param1,RelationType.Middle_Middle);
         }
      }
      
      public function toggleStatus() : void
      {
         if(this.isTop)
         {
            this.hide();
         }
         else
         {
            this.show();
         }
      }
      
      public function get isShowing() : Boolean
      {
         return parent != null;
      }
      
      public function get isTop() : Boolean
      {
         return parent != null && parent.getChildIndex(this) == parent.numChildren - 1;
      }
      
      public function get modal() : Boolean
      {
         return this._modal;
      }
      
      public function set modal(param1:Boolean) : void
      {
         this._modal = param1;
      }
      
      public function bringToFront() : void
      {
         this.root.bringToFront(this);
      }
      
      public function showModalWait(param1:int = 0) : void
      {
         if(param1 != 0)
         {
            this._requestingCmd = param1;
         }
         if(Boolean(UIConfig.windowModalWaiting))
         {
            if(!this._modalWaitPane)
            {
               this._modalWaitPane = UIPackage.createObjectFromURL(UIConfig.windowModalWaiting);
            }
            this.layoutModalWaitPane();
            addChild(this._modalWaitPane);
         }
      }
      
      protected function layoutModalWaitPane() : void
      {
         var _loc1_:Point = null;
         if(this._contentArea != null)
         {
            _loc1_ = this._frame.localToGlobal();
            _loc1_ = this.globalToLocal(_loc1_.x,_loc1_.y);
            this._modalWaitPane.setXY(_loc1_.x + this._contentArea.x,_loc1_.y + this._contentArea.y);
            this._modalWaitPane.setSize(this._contentArea.width,this._contentArea.height);
         }
         else
         {
            this._modalWaitPane.setSize(this.width,this.height);
         }
      }
      
      public function closeModalWait(param1:int = 0) : Boolean
      {
         if(param1 != 0)
         {
            if(this._requestingCmd != param1)
            {
               return false;
            }
         }
         this._requestingCmd = 0;
         if(Boolean(this._modalWaitPane) && this._modalWaitPane.parent != null)
         {
            removeChild(this._modalWaitPane);
         }
         return true;
      }
      
      public function get modalWaiting() : Boolean
      {
         return Boolean(this._modalWaitPane) && this._modalWaitPane.parent != null;
      }
      
      public function init() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:IUISource = null;
         if(this._inited || this._loading)
         {
            return;
         }
         if(this._uiSources.length > 0)
         {
            this._loading = false;
            _loc1_ = int(this._uiSources.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               _loc3_ = this._uiSources[_loc2_];
               if(!_loc3_.loaded)
               {
                  _loc3_.load(this.__uiLoadComplete);
                  this._loading = true;
               }
               _loc2_++;
            }
            if(!this._loading)
            {
               this._init();
            }
         }
         else
         {
            this._init();
         }
      }
      
      protected function onInit() : void
      {
      }
      
      protected function onShown() : void
      {
      }
      
      protected function onHide() : void
      {
      }
      
      protected function doShowAnimation() : void
      {
         this.onShown();
      }
      
      protected function doHideAnimation() : void
      {
         this.hideImmediately();
      }
      
      private function __uiLoadComplete() : void
      {
         var _loc3_:IUISource = null;
         var _loc1_:int = int(this._uiSources.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._uiSources[_loc2_];
            if(!_loc3_.loaded)
            {
               return;
            }
            _loc2_++;
         }
         this._loading = false;
         this._init();
      }
      
      private function _init() : void
      {
         this._inited = true;
         this.onInit();
         if(this.isShowing)
         {
            this.doShowAnimation();
         }
      }
      
      override public function dispose() : void
      {
         displayObject.removeEventListener(Event.ADDED_TO_STAGE,this.__onShown);
         displayObject.removeEventListener(Event.REMOVED_FROM_STAGE,this.__onHidden);
         if(parent != null)
         {
            this.hideImmediately();
         }
         super.dispose();
      }
      
      protected function closeEventHandler(param1:Event) : void
      {
         this.hide();
      }
      
      private function __onShown(param1:Event) : void
      {
         if(param1.target == displayObject)
         {
            if(!this._inited)
            {
               this.init();
            }
            else
            {
               this.doShowAnimation();
            }
         }
      }
      
      private function __onHidden(param1:Event) : void
      {
         if(param1.target == displayObject)
         {
            this.closeModalWait();
            this.onHide();
         }
      }
      
      private function __mouseDown(param1:Event) : void
      {
         if(this.isShowing && this.bringToFontOnClick)
         {
            this.bringToFront();
         }
      }
      
      private function __dragStart(param1:DragEvent) : void
      {
         param1.preventDefault();
         this.startDrag(param1.touchPointID);
      }
   }
}

