// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.event.ItemEvent;
   import com.fairygui.event.StateChangeEvent;
   import com.fairygui.utils.ToolSet;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   [Event(name="stateChanged",type="com.fairygui.event.StateChangeEvent")]
   public class GComboBox extends GComponent
   {
      
      public var dropdown:GComponent;
      
      protected var _titleObject:GObject;
      
      protected var _iconObject:GObject;
      
      protected var _list:GList;
      
      protected var _items:Array;
      
      protected var _icons:Array;
      
      protected var _values:Array;
      
      protected var _popupDownward:Object;
      
      private var _visibleItemCount:int;
      
      private var _itemsUpdated:Boolean;
      
      private var _selectedIndex:int;
      
      private var _buttonController:Controller;
      
      private var _over:Boolean;
      
      private var _selectionController:Controller;
      
      public function GComboBox()
      {
         super();
         this._visibleItemCount = UIConfig.defaultComboBoxVisibleItemCount;
         this._itemsUpdated = true;
         this._selectedIndex = -1;
         this._items = [];
         this._values = [];
         this._popupDownward = null;
      }
      
      final override public function get text() : String
      {
         if(Boolean(this._titleObject))
         {
            return this._titleObject.text;
         }
         return null;
      }
      
      override public function set text(param1:String) : void
      {
         if(Boolean(this._titleObject))
         {
            this._titleObject.text = param1;
         }
         updateGear(6);
      }
      
      final public function get titleColor() : uint
      {
         if(this._titleObject is GTextField)
         {
            return GTextField(this._titleObject).color;
         }
         if(this._titleObject is GLabel)
         {
            return GLabel(this._titleObject).titleColor;
         }
         if(this._titleObject is GButton)
         {
            return GButton(this._titleObject).titleColor;
         }
         return 0;
      }
      
      public function set titleColor(param1:uint) : void
      {
         if(this._titleObject is GTextField)
         {
            GTextField(this._titleObject).color = param1;
         }
         else if(this._titleObject is GLabel)
         {
            GLabel(this._titleObject).titleColor = param1;
         }
         else if(this._titleObject is GButton)
         {
            GButton(this._titleObject).titleColor = param1;
         }
      }
      
      final override public function get icon() : String
      {
         if(Boolean(this._iconObject))
         {
            return this._iconObject.icon;
         }
         return null;
      }
      
      override public function set icon(param1:String) : void
      {
         if(Boolean(this._iconObject))
         {
            this._iconObject.icon = param1;
         }
         updateGear(7);
      }
      
      final public function get visibleItemCount() : int
      {
         return this._visibleItemCount;
      }
      
      public function set visibleItemCount(param1:int) : void
      {
         this._visibleItemCount = param1;
      }
      
      public function get popupDownward() : Object
      {
         return this._popupDownward;
      }
      
      public function set popupDownward(param1:Object) : void
      {
         this._popupDownward = param1;
      }
      
      final public function get items() : Array
      {
         return this._items;
      }
      
      public function set items(param1:Array) : void
      {
         if(!param1)
         {
            this._items.length = 0;
         }
         else
         {
            this._items = param1.concat();
         }
         if(this._items.length > 0)
         {
            if(this._selectedIndex >= this._items.length)
            {
               this._selectedIndex = this._items.length - 1;
            }
            else if(this._selectedIndex == -1)
            {
               this._selectedIndex = 0;
            }
            this.text = this._items[this._selectedIndex];
            if(this._icons != null && this._selectedIndex < this._icons.length)
            {
               this.icon = this._icons[this._selectedIndex];
            }
         }
         else
         {
            this.text = "";
            if(this._icons != null)
            {
               this.icon = null;
            }
            this._selectedIndex = -1;
         }
         this._itemsUpdated = true;
      }
      
      final public function get icons() : Array
      {
         return this._icons;
      }
      
      public function set icons(param1:Array) : void
      {
         this._icons = param1;
         if(this._icons != null && this._selectedIndex != -1 && this._selectedIndex < this._icons.length)
         {
            this.icon = this._icons[this._selectedIndex];
         }
      }
      
      final public function get values() : Array
      {
         return this._values;
      }
      
      public function set values(param1:Array) : void
      {
         if(!param1)
         {
            this._values.length = 0;
         }
         else
         {
            this._values = param1.concat();
         }
      }
      
      override public function get selectedIndex() : int
      {
         return this._selectedIndex;
      }
      
      override public function set selectedIndex(param1:int) : void
      {
         if(this._selectedIndex == param1)
         {
            return;
         }
         this._selectedIndex = param1;
         if(this._selectedIndex >= 0 && this._selectedIndex < this._items.length)
         {
            this.text = this._items[this._selectedIndex];
            if(this._icons != null && this._selectedIndex < this._icons.length)
            {
               this.icon = this._icons[this._selectedIndex];
            }
         }
         else
         {
            this.text = "";
            if(this._icons != null)
            {
               this.icon = null;
            }
         }
         this.updateSelectionController();
      }
      
      public function get value() : String
      {
         return this._values[this._selectedIndex];
      }
      
      public function set value(param1:String) : void
      {
         var _loc2_:int = this._values.indexOf(param1);
         if(_loc2_ == -1 && param1 == null)
         {
            _loc2_ = this._values.indexOf("");
         }
         if(_loc2_ == -1)
         {
            _loc2_ = 0;
         }
         this.selectedIndex = _loc2_;
      }
      
      public function get selectionController() : Controller
      {
         return this._selectionController;
      }
      
      public function set selectionController(param1:Controller) : void
      {
         this._selectionController = param1;
      }
      
      protected function setState(param1:String) : void
      {
         if(Boolean(this._buttonController))
         {
            this._buttonController.selectedPage = param1;
         }
      }
      
      protected function setCurrentState() : void
      {
         if(Boolean(this.grayed) && Boolean(this._buttonController) && this._buttonController.hasPage(GButton.DISABLED))
         {
            this.setState(GButton.DISABLED);
         }
         else
         {
            this.setState(this._over ? GButton.OVER : GButton.UP);
         }
      }
      
      public function getTextField() : GTextField
      {
         if(this._titleObject is GTextField)
         {
            return GTextField(this._titleObject);
         }
         if(this._titleObject is GLabel)
         {
            return GLabel(this._titleObject).getTextField();
         }
         if(this._titleObject is GButton)
         {
            return GButton(this._titleObject).getTextField();
         }
         return null;
      }
      
      override protected function handleGrayedChanged() : void
      {
         if(Boolean(this._buttonController) && this._buttonController.hasPage(GButton.DISABLED))
         {
            if(this.grayed)
            {
               this.setState(GButton.DISABLED);
            }
            else
            {
               this.setState(GButton.UP);
            }
         }
         else
         {
            super.handleGrayedChanged();
         }
      }
      
      override public function handleControllerChanged(param1:Controller) : void
      {
         super.handleControllerChanged(param1);
         if(this._selectionController == param1)
         {
            this.selectedIndex = param1.selectedIndex;
         }
      }
      
      private function updateSelectionController() : void
      {
         var _loc1_:Controller = null;
         if(this._selectionController != null && !this._selectionController.changing && this._selectedIndex < this._selectionController.pageCount)
         {
            _loc1_ = this._selectionController;
            this._selectionController = null;
            _loc1_.selectedIndex = this._selectedIndex;
            this._selectionController = _loc1_;
         }
      }
      
      override public function dispose() : void
      {
         if(Boolean(this.dropdown))
         {
            this.dropdown.dispose();
            this.dropdown = null;
         }
         super.dispose();
      }
      
      override public function getProp(param1:int) : *
      {
         var _loc2_:GTextField = null;
         switch(param1)
         {
            case ObjectPropID.Color:
               return this.titleColor;
            case ObjectPropID.OutlineColor:
               _loc2_ = this.getTextField();
               if(Boolean(_loc2_))
               {
                  return _loc2_.strokeColor;
               }
               return 0;
               break;
            case ObjectPropID.FontSize:
               _loc2_ = this.getTextField();
               if(Boolean(_loc2_))
               {
                  return _loc2_.fontSize;
               }
               return 0;
               break;
            default:
               return super.getProp(param1);
         }
      }
      
      override public function setProp(param1:int, param2:*) : void
      {
         var _loc3_:GTextField = null;
         switch(param1)
         {
            case ObjectPropID.Color:
               this.titleColor = param2;
               break;
            case ObjectPropID.OutlineColor:
               _loc3_ = this.getTextField();
               if(Boolean(_loc3_))
               {
                  _loc3_.strokeColor = param2;
               }
               break;
            case ObjectPropID.FontSize:
               _loc3_ = this.getTextField();
               if(Boolean(_loc3_))
               {
                  _loc3_.fontSize = param2;
               }
               break;
            default:
               super.setProp(param1,param2);
         }
      }
      
      override protected function constructFromXML(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.constructFromXML(param1,param2);
         param1 = param1.ComboBox[0];
         this._buttonController = getController("button");
         this._titleObject = getChild("title");
         this._iconObject = getChild("icon");
         _loc3_ = transformUrl(param1.@dropdown,param2);
         if(Boolean(_loc3_))
         {
            this.dropdown = UIPackage.createObjectFromURL(_loc3_) as GComponent;
            if(!this.dropdown)
            {
               return;
            }
            this._list = this.dropdown.getChild("list").asList;
            if(this._list == null)
            {
               return;
            }
            this._list.addEventListener(ItemEvent.CLICK,this.__clickItem);
            this._list.addRelation(this.dropdown,RelationType.Width);
            this._list.removeRelation(this.dropdown,RelationType.Height);
            this.dropdown.addRelation(this._list,RelationType.Height);
            this.dropdown.removeRelation(this._list,RelationType.Width);
            this.dropdown.displayObject.addEventListener(Event.REMOVED_FROM_STAGE,this.__popupWinClosed);
         }
         this.opaque = true;
         if(!GRoot.touchScreen)
         {
            displayObject.addEventListener(MouseEvent.ROLL_OVER,this.__rollover);
            displayObject.addEventListener(MouseEvent.ROLL_OUT,this.__rollout);
         }
         this.addEventListener(GTouchEvent.BEGIN,this.__mousedown);
         this.addEventListener(GTouchEvent.END,this.__mouseup);
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:XMLList = null;
         var _loc5_:int = 0;
         var _loc6_:XML = null;
         super.setup_afterAdd(param1,param2);
         param1 = param1.ComboBox[0];
         if(Boolean(param1))
         {
            _loc3_ = param1.@titleColor;
            if(Boolean(_loc3_))
            {
               this.titleColor = ToolSet.convertFromHtmlColor(_loc3_);
            }
            _loc3_ = param1.@visibleItemCount;
            if(Boolean(_loc3_))
            {
               this._visibleItemCount = parseInt(_loc3_);
            }
            _loc4_ = param1.item;
            _loc5_ = 0;
            for each(_loc6_ in _loc4_)
            {
               this._items.push(String(_loc6_.@title));
               this._values.push(String(_loc6_.@value));
               _loc3_ = _loc6_.@icon;
               if(Boolean(_loc3_))
               {
                  if(!this._icons)
                  {
                     this._icons = new Array(_loc4_.length());
                  }
                  this._icons[_loc5_] = transformUrl(_loc3_,param2);
               }
               _loc5_++;
            }
            _loc3_ = param1.@title;
            if(Boolean(_loc3_))
            {
               this.text = _loc3_;
               this._selectedIndex = this._items.indexOf(_loc3_);
            }
            else if(this._items.length > 0)
            {
               this._selectedIndex = 0;
               this.text = this._items[0];
            }
            else
            {
               this._selectedIndex = -1;
            }
            _loc3_ = param1.@icon;
            if(Boolean(_loc3_))
            {
               this.icon = transformUrl(_loc3_,param2);
            }
            _loc3_ = param1.@direction;
            if(Boolean(_loc3_))
            {
               if(_loc3_ == "up")
               {
                  this._popupDownward = false;
               }
               else if(_loc3_ == "down")
               {
                  this._popupDownward = true;
               }
            }
            _loc3_ = param1.@selectionController;
            if(Boolean(_loc3_))
            {
               this._selectionController = parent.getController(_loc3_);
            }
         }
      }
      
      protected function showDropdown() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:GObject = null;
         if(this._itemsUpdated)
         {
            this._itemsUpdated = false;
            this._list.removeChildrenToPool();
            _loc1_ = int(this._items.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               _loc3_ = this._list.addItemFromPool();
               _loc3_.name = _loc2_ < this._values.length ? this._values[_loc2_] : "";
               _loc3_.text = this._items[_loc2_];
               _loc3_.icon = this._icons != null && _loc2_ < this._icons.length ? this._icons[_loc2_] : null;
               _loc2_++;
            }
            this._list.resizeToFit(this._visibleItemCount);
         }
         this._list.selectedIndex = -1;
         this.dropdown.width = this.width;
         this._list.ensureBoundsCorrect();
         this.root.togglePopup(this.dropdown,this,this._popupDownward);
         if(Boolean(this.dropdown.parent))
         {
            this.setState(GButton.DOWN);
         }
      }
      
      private function __popupWinClosed(param1:Event) : void
      {
         this.setCurrentState();
      }
      
      private function __clickItem(param1:ItemEvent) : void
      {
         if(this.dropdown.parent is GRoot)
         {
            GRoot(this.dropdown.parent).hidePopup(this.dropdown);
         }
         this._selectedIndex = int.MIN_VALUE;
         this.selectedIndex = this._list.getChildIndex(param1.itemObject);
         dispatchEvent(new StateChangeEvent(StateChangeEvent.CHANGED));
      }
      
      private function __rollover(param1:Event) : void
      {
         this._over = true;
         if(this.isDown || Boolean(this.dropdown) && Boolean(this.dropdown.parent))
         {
            return;
         }
         this.setCurrentState();
      }
      
      private function __rollout(param1:Event) : void
      {
         this._over = false;
         if(this.isDown || Boolean(this.dropdown) && Boolean(this.dropdown.parent))
         {
            return;
         }
         this.setCurrentState();
      }
      
      private function __mousedown(param1:GTouchEvent) : void
      {
         if(param1.realTarget is TextField && TextField(param1.realTarget).type == TextFieldType.INPUT)
         {
            return;
         }
         if(Boolean(this.dropdown))
         {
            this.showDropdown();
         }
      }
      
      private function __mouseup(param1:Event) : void
      {
         if(Boolean(this.dropdown) && !this.dropdown.parent)
         {
            this.setCurrentState();
         }
      }
   }
}

