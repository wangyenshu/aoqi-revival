// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.event.GTouchEvent;
   import mmo.common.CommonUtil;
   
   public class PageEmulator extends SpriteEmulator
   {
      
      public var renderHandler:Function;
      
      public var selectHandler:Function;
      
      public var pageRefreshHandler:Function;
      
      protected var _array:Array;
      
      private var _currentPage:int;
      
      private var _totoalPage:int;
      
      private var _selectionMode:int;
      
      private var _children:Vector.<GObject>;
      
      private var _btnL:GButton;
      
      private var _btnR:GButton;
      
      private var _selectedIndexs:Array = [];
      
      public function PageEmulator(param1:GComponent, param2:int = 0)
      {
         super(param1);
         this.selectionMode = param2;
      }
      
      override public function set source(param1:*) : void
      {
         var _loc2_:GComponent = null;
         var _loc3_:int = 0;
         var _loc4_:GObject = null;
         if(Boolean(param1))
         {
            super.source = param1;
            _loc2_ = this.source as GComponent;
            this._children = new Vector.<GObject>();
            _loc3_ = 0;
            while(true)
            {
               _loc4_ = _loc2_.getChild("item" + _loc3_);
               if(_loc4_ == null)
               {
                  break;
               }
               this._children.push(_loc4_);
               _loc3_++;
            }
            this._btnL = _loc2_.getChild("btnL") as GButton;
            this._btnR = _loc2_.getChild("btnR") as GButton;
            if(Boolean(this._btnL))
            {
               this._btnL.addEventListener(GTouchEvent.CLICK,this.onClickPage);
            }
            if(Boolean(this._btnR))
            {
               this._btnR.addEventListener(GTouchEvent.CLICK,this.onClickPage);
            }
         }
      }
      
      public function get selectionMode() : int
      {
         return this._selectionMode;
      }
      
      public function get currentPage() : int
      {
         return this._currentPage;
      }
      
      public function get childrenLength() : int
      {
         return this._children.length;
      }
      
      public function set selectionMode(param1:int) : void
      {
         var _loc2_:GObject = null;
         var _loc3_:GButton = null;
         this._selectionMode = param1;
         this._selectedIndexs.length = 0;
         for each(_loc2_ in this._children)
         {
            if(_loc2_ is GButton && param1 != PageSelectionMode.None)
            {
               _loc3_ = GButton(_loc2_);
               _loc3_.selected = false;
               _loc3_.changeStateOnClick = false;
               _loc3_.useHandCursor = false;
            }
            _loc2_.addEventListener(GTouchEvent.CLICK,this.onClickItem);
         }
      }
      
      public function get length() : int
      {
         return Boolean(this._array) ? int(this._array.length) : 0;
      }
      
      public function get array() : Array
      {
         return this._array;
      }
      
      public function set array(param1:Array) : *
      {
         this._array = param1 || [];
         this._currentPage = 1;
         this._totoalPage = Math.max(1,Math.ceil(this._array.length / this._children.length));
         this.refreshPage();
      }
      
      public function get selectedIndex() : int
      {
         if(this._selectedIndexs.length > 0)
         {
            return this._selectedIndexs[0];
         }
         return -1;
      }
      
      public function set selectedIndex(param1:int) : void
      {
         if(param1 >= 0 && param1 < this.length)
         {
            if(this._selectionMode != PageSelectionMode.Single)
            {
               this.clearSelection();
            }
            this.addSelection(param1);
         }
         else
         {
            this.clearSelection();
         }
         CommonUtil.applyCallback(this.selectHandler,[param1]);
      }
      
      public function addSelection(param1:int) : void
      {
         if(this._selectionMode == PageSelectionMode.None)
         {
            return;
         }
         if(this._selectionMode == PageSelectionMode.Single)
         {
            this.clearSelection();
         }
         var _loc2_:GButton = this._children[param1 % this._children.length].asButton;
         if(_loc2_ != null && !_loc2_.selected)
         {
            this.setButtonState(_loc2_,true);
         }
      }
      
      public function clearSelection() : void
      {
         var _loc2_:GButton = null;
         var _loc1_:* = 0;
         while(_loc1_ < this._children.length)
         {
            _loc2_ = this._children[_loc1_].asButton;
            if(_loc2_ != null)
            {
               _loc2_.selected = false;
            }
            _loc1_++;
         }
         this._selectedIndexs.length = 0;
      }
      
      public function getCell(param1:int) : GObject
      {
         param1 %= this._children.length;
         if(param1 >= 0 && param1 < this._children.length)
         {
            return this._children[param1];
         }
         return null;
      }
      
      public function getItem(param1:int) : *
      {
         if(param1 > -1 && param1 < this._array.length)
         {
            return this._array[param1];
         }
         return null;
      }
      
      public function refreshPage() : void
      {
         var _loc3_:Boolean = false;
         var _loc4_:Boolean = false;
         var _loc5_:GObject = null;
         if(Boolean(this._btnL))
         {
            _loc3_ = this._currentPage == 1;
            this._btnL.touchable = !_loc3_;
            this._btnL.grayed = _loc3_;
         }
         if(Boolean(this._btnR))
         {
            _loc4_ = this._currentPage == this._totoalPage;
            this._btnR.touchable = !_loc4_;
            this._btnR.grayed = _loc4_;
         }
         var _loc1_:int = (this._currentPage - 1) * this._children.length;
         var _loc2_:* = 0;
         while(_loc2_ < this._children.length)
         {
            _loc5_ = this._children[_loc2_];
            if(_loc1_ < this.length)
            {
               _loc5_.visible = true;
               if(_loc5_ is GButton)
               {
                  GButton(_loc5_).selected = this._selectedIndexs.indexOf(_loc1_) != -1;
               }
               CommonUtil.applyCallback(this.renderHandler,[_loc5_,_loc1_]);
               _loc1_++;
            }
            else
            {
               _loc5_.visible = false;
            }
            _loc2_++;
         }
         CommonUtil.applyCallback(this.pageRefreshHandler,[this._currentPage,this._totoalPage]);
      }
      
      private function onClickPage(param1:GTouchEvent) : void
      {
         var _loc2_:GObject = GObject(param1.currentTarget);
         if(_loc2_ == this._btnL)
         {
            --this._currentPage;
         }
         else if(_loc2_ == this._btnR)
         {
            ++this._currentPage;
         }
         this.refreshPage();
      }
      
      private function onClickItem(param1:GTouchEvent) : void
      {
         var _loc2_:GObject = GObject(param1.currentTarget);
         if(!(_loc2_ is GButton) || this._selectionMode == PageSelectionMode.None)
         {
            return;
         }
         var _loc3_:GButton = GButton(_loc2_);
         if(this._selectionMode == PageSelectionMode.Single)
         {
            if(!_loc3_.selected)
            {
               this.clearSelection();
               this.setButtonState(_loc3_,true);
            }
         }
         else if(this._selectionMode == PageSelectionMode.Multiple_SingleClick)
         {
            this.setButtonState(_loc3_,!_loc3_.selected);
         }
         else if(!_loc3_.selected)
         {
            this.clearSelectionExcept(_loc3_);
            this.setButtonState(_loc3_,true);
         }
         else
         {
            this.clearSelectionExcept(_loc3_);
         }
         CommonUtil.applyCallback(this.selectHandler,[this.getCellIndex(_loc3_)]);
      }
      
      private function clearSelectionExcept(param1:GObject) : void
      {
         var _loc3_:GButton = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._children.length)
         {
            _loc3_ = this._children[_loc2_].asButton;
            if(_loc3_ != null && _loc3_ != param1)
            {
               this.setButtonState(_loc3_,false);
            }
            _loc2_++;
         }
      }
      
      private function getCellIndex(param1:GObject) : int
      {
         return this._children.indexOf(param1) + (this._currentPage - 1) * this._children.length;
      }
      
      private function setButtonState(param1:GButton, param2:Boolean) : void
      {
         param1.selected = param2;
         var _loc3_:int = this.getCellIndex(param1);
         var _loc4_:int = this._selectedIndexs.indexOf(_loc3_);
         if(param2)
         {
            if(_loc4_ == -1)
            {
               this._selectedIndexs.push(_loc3_);
            }
         }
         else if(_loc4_ != -1)
         {
            this._selectedIndexs.splice(_loc4_,1);
         }
      }
   }
}

