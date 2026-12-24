// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.event.StateChangeEvent;
   import com.fairygui.utils.GTimers;
   import com.fairygui.utils.ToolSet;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.media.Sound;
   
   [Event(name="stateChanged",type="com.fairygui.event.StateChangeEvent")]
   public class GButton extends GComponent
   {
      
      public static const UP:String = "up";
      
      public static const DOWN:String = "down";
      
      public static const OVER:String = "over";
      
      public static const SELECTED_OVER:String = "selectedOver";
      
      public static const DISABLED:String = "disabled";
      
      public static const SELECTED_DISABLED:String = "selectedDisabled";
      
      protected var _titleObject:GObject;
      
      protected var _iconObject:GObject;
      
      protected var _relatedController:Controller;
      
      private var _mode:int;
      
      private var _selected:Boolean;
      
      private var _enabled:Boolean = true;
      
      private var _title:String;
      
      private var _selectedTitle:String;
      
      private var _icon:String;
      
      private var _selectedIcon:String;
      
      private var _sound:String;
      
      private var _soundVolumeScale:Number;
      
      private var _pageOption:PageOption;
      
      private var _buttonController:Controller;
      
      private var _changeStateOnClick:Boolean;
      
      private var _linkedPopup:GObject;
      
      private var _hasDisabledPage:Boolean;
      
      private var _downEffect:int;
      
      private var _downEffectValue:Number;
      
      private var _useHandCursor:Boolean;
      
      private var _downScaled:Boolean;
      
      private var _over:Boolean;
      
      public function GButton(param1:DisplayObject = null)
      {
         super(param1);
         this._mode = ButtonMode.Common;
         this._title = "";
         this._icon = "";
         this._sound = UIConfig.buttonSound;
         this._soundVolumeScale = UIConfig.buttonSoundVolumeScale;
         this._pageOption = new PageOption();
         this._changeStateOnClick = true;
         this._downEffectValue = 0.8;
         this._useHandCursor = UIConfig.buttonUseHandCursor;
         if(this._useHandCursor)
         {
            Sprite(this.displayObject).buttonMode = true;
            Sprite(this.displayObject).useHandCursor = true;
         }
      }
      
      override public function get icon() : String
      {
         return this._icon;
      }
      
      override public function set icon(param1:String) : void
      {
         this._icon = param1;
         param1 = this._selected && Boolean(this._selectedIcon) ? this._selectedIcon : this._icon;
         if(this._iconObject != null)
         {
            this._iconObject.icon = param1;
         }
         updateGear(7);
      }
      
      final public function get selectedIcon() : String
      {
         return this._selectedIcon;
      }
      
      public function set selectedIcon(param1:String) : void
      {
         this._selectedIcon = param1;
         param1 = this._selected && Boolean(this._selectedIcon) ? this._selectedIcon : this._icon;
         if(this._iconObject != null)
         {
            this._iconObject.icon = param1;
         }
      }
      
      final public function get title() : String
      {
         return this._title;
      }
      
      public function set title(param1:String) : void
      {
         this._title = param1;
         if(Boolean(this._titleObject))
         {
            this._titleObject.text = this._selected && Boolean(this._selectedTitle) ? this._selectedTitle : this._title;
         }
         updateGear(6);
      }
      
      final override public function get text() : String
      {
         return this.title;
      }
      
      override public function set text(param1:String) : void
      {
         this.title = param1;
      }
      
      final public function get selectedTitle() : String
      {
         return this._selectedTitle;
      }
      
      public function set selectedTitle(param1:String) : void
      {
         this._selectedTitle = param1;
         if(Boolean(this._titleObject))
         {
            this._titleObject.text = this._selected && Boolean(this._selectedTitle) ? this._selectedTitle : this._title;
         }
      }
      
      final public function get titleColor() : uint
      {
         var _loc1_:GTextField = this.getTextField();
         if(Boolean(_loc1_))
         {
            return _loc1_.color;
         }
         return 0;
      }
      
      public function set titleColor(param1:uint) : void
      {
         var _loc2_:GTextField = this.getTextField();
         if(Boolean(_loc2_))
         {
            _loc2_.color = param1;
         }
         updateGear(4);
      }
      
      final public function get titleFontSize() : int
      {
         var _loc1_:GTextField = this.getTextField();
         if(Boolean(_loc1_))
         {
            return _loc1_.fontSize;
         }
         return 0;
      }
      
      public function set titleFontSize(param1:int) : void
      {
         var _loc2_:GTextField = this.getTextField();
         if(Boolean(_loc2_))
         {
            _loc2_.fontSize = param1;
         }
      }
      
      final public function get sound() : String
      {
         return this._sound;
      }
      
      public function set sound(param1:String) : void
      {
         this._sound = param1;
      }
      
      public function get soundVolumeScale() : Number
      {
         return this._soundVolumeScale;
      }
      
      public function set soundVolumeScale(param1:Number) : void
      {
         this._soundVolumeScale = param1;
      }
      
      public function set selected(param1:Boolean) : void
      {
         var _loc2_:String = null;
         if(this._mode == ButtonMode.Common)
         {
            return;
         }
         if(this._selected != param1)
         {
            this._selected = param1;
            this.setCurrentState();
            if(Boolean(this._selectedTitle) && Boolean(this._titleObject))
            {
               this._titleObject.text = this._selected ? this._selectedTitle : this._title;
            }
            if(Boolean(this._selectedIcon))
            {
               _loc2_ = this._selected ? this._selectedIcon : this._icon;
               if(this._iconObject != null)
               {
                  this._iconObject.icon = _loc2_;
               }
            }
            if(Boolean(this._relatedController) && Boolean(_parent) && !_parent._buildingDisplayList)
            {
               if(this._selected)
               {
                  this._relatedController.selectedPageId = this._pageOption.id;
                  if(this._relatedController._autoRadioGroupDepth)
                  {
                     _parent.adjustRadioGroupDepth(this,this._relatedController);
                  }
               }
               else if(this._mode == ButtonMode.Check && this._relatedController.selectedPageId == this._pageOption.id)
               {
                  this._relatedController.oppositePageId = this._pageOption.id;
               }
            }
         }
      }
      
      final public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set enabled(param1:Boolean) : void
      {
         this._enabled = param1;
      }
      
      final public function get enabled() : Boolean
      {
         return this._enabled;
      }
      
      final public function get mode() : int
      {
         return this._mode;
      }
      
      public function set mode(param1:int) : void
      {
         if(this._mode != param1)
         {
            if(param1 == ButtonMode.Common)
            {
               this.selected = false;
            }
            this._mode = param1;
         }
      }
      
      final public function get useHandCursor() : Boolean
      {
         return this._useHandCursor;
      }
      
      public function set useHandCursor(param1:Boolean) : void
      {
         this._useHandCursor = param1;
         Sprite(this.displayObject).buttonMode = this._useHandCursor;
         Sprite(this.displayObject).useHandCursor = this._useHandCursor;
      }
      
      final public function get relatedController() : Controller
      {
         return this._relatedController;
      }
      
      public function set relatedController(param1:Controller) : void
      {
         if(param1 != this._relatedController)
         {
            this._relatedController = param1;
            this._pageOption.controller = param1;
            this._pageOption.clear();
         }
      }
      
      final public function get pageOption() : PageOption
      {
         return this._pageOption;
      }
      
      final public function get changeStateOnClick() : Boolean
      {
         return this._changeStateOnClick;
      }
      
      final public function set changeStateOnClick(param1:Boolean) : void
      {
         this._changeStateOnClick = param1;
      }
      
      final public function get linkedPopup() : GObject
      {
         return this._linkedPopup;
      }
      
      final public function set linkedPopup(param1:GObject) : void
      {
         this._linkedPopup = param1;
      }
      
      public function addStateListener(param1:Function) : void
      {
         addEventListener(StateChangeEvent.CHANGED,param1);
      }
      
      public function removeStateListener(param1:Function) : void
      {
         removeEventListener(StateChangeEvent.CHANGED,param1);
      }
      
      public function fireClick(param1:Boolean = true) : void
      {
         var downEffect:Boolean = param1;
         if(downEffect && this._mode == ButtonMode.Common)
         {
            this.setState(OVER);
            GTimers.inst.add(100,1,function():void
            {
               setState(DOWN);
            });
            GTimers.inst.add(200,1,function():void
            {
               setState(UP);
            });
         }
         this.__click(null);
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
      
      protected function setState(param1:String) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:uint = 0;
         var _loc5_:int = 0;
         var _loc6_:GObject = null;
         if(!this._enabled)
         {
            return;
         }
         if(Boolean(this._buttonController))
         {
            this._buttonController.selectedPage = param1;
         }
         if(this._downEffect == 1)
         {
            if(!this.isDisposed)
            {
               this.filters = null;
            }
            _loc2_ = this.numChildren;
            if(param1 == DOWN || param1 == SELECTED_OVER || param1 == SELECTED_DISABLED)
            {
               _loc3_ = this._downEffectValue * 255;
               _loc4_ = (_loc3_ << 16) + (_loc3_ << 8) + _loc3_;
               _loc5_ = 0;
               while(_loc5_ < _loc2_)
               {
                  _loc6_ = this.getChildAt(_loc5_);
                  if(!(_loc6_ is GTextField))
                  {
                     _loc6_.setProp(ObjectPropID.Color,_loc4_);
                  }
                  _loc5_++;
               }
            }
            else if(param1 == OVER)
            {
               this.filters = ToolSet.BRIGHT_FILTERS;
            }
            else
            {
               _loc5_ = 0;
               while(_loc5_ < _loc2_)
               {
                  _loc6_ = this.getChildAt(_loc5_);
                  if(!(_loc6_ is GTextField))
                  {
                     _loc6_.setProp(ObjectPropID.Color,16777215);
                  }
                  _loc5_++;
               }
            }
         }
         else if(this._downEffect == 2)
         {
            if(param1 == DOWN || param1 == SELECTED_OVER || param1 == SELECTED_DISABLED)
            {
               if(!this._downScaled)
               {
                  setScale(this.scaleX * this._downEffectValue,this.scaleY * this._downEffectValue);
                  this._downScaled = true;
               }
            }
            else if(this._downScaled)
            {
               setScale(this.scaleX / this._downEffectValue,this.scaleY / this._downEffectValue);
               this._downScaled = false;
            }
         }
      }
      
      protected function setCurrentState() : void
      {
         if(Boolean(this.grayed) && Boolean(this._buttonController) && this._buttonController.hasPage(DISABLED))
         {
            if(this._selected)
            {
               this.setState(SELECTED_DISABLED);
            }
            else
            {
               this.setState(DISABLED);
            }
         }
         else if(this._selected)
         {
            this.setState(this._over ? SELECTED_OVER : DOWN);
         }
         else
         {
            this.setState(this._over ? OVER : UP);
         }
      }
      
      override public function handleControllerChanged(param1:Controller) : void
      {
         super.handleControllerChanged(param1);
         if(this._relatedController == param1)
         {
            this.selected = this._pageOption.id == param1.selectedPageId;
         }
      }
      
      override protected function handleGrayedChanged() : void
      {
         if(Boolean(this._buttonController) && this._buttonController.hasPage(DISABLED))
         {
            if(this.grayed)
            {
               if(this._selected)
               {
                  this.setState(SELECTED_DISABLED);
               }
               else
               {
                  this.setState(DISABLED);
               }
            }
            else if(this._selected)
            {
               this.setState(DOWN);
            }
            else
            {
               this.setState(UP);
            }
         }
         else
         {
            super.handleGrayedChanged();
         }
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
               return this.titleFontSize;
            case ObjectPropID.Selected:
               return this.selected;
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
               this.titleFontSize = param2;
               break;
            case ObjectPropID.Selected:
               this.selected = param2;
               break;
            default:
               super.setProp(param1,param2);
         }
      }
      
      override protected function constructFromXML(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.constructFromXML(param1,param2);
         param1 = param1.Button[0];
         _loc3_ = param1.@mode;
         if(Boolean(_loc3_))
         {
            this._mode = ButtonMode.parse(_loc3_);
         }
         _loc3_ = param1.@sound;
         if(Boolean(_loc3_))
         {
            this._sound = transformUrl(_loc3_,param2);
         }
         _loc3_ = param1.@volume;
         if(Boolean(_loc3_))
         {
            this._soundVolumeScale = parseInt(_loc3_) / 100;
         }
         _loc3_ = param1.@downEffect;
         if(Boolean(_loc3_))
         {
            this._downEffect = _loc3_ == "dark" ? 1 : (_loc3_ == "scale" ? 2 : 0);
            _loc3_ = param1.@downEffectValue;
            this._downEffectValue = parseFloat(_loc3_);
            if(this._downEffect == 2)
            {
               this.setPivot(0.5,0.5);
            }
         }
         this._buttonController = getController("button");
         this._titleObject = getChild("title");
         this._iconObject = getChild("icon");
         if(this._titleObject != null)
         {
            this._title = this._titleObject.text;
         }
         if(this._iconObject != null)
         {
            this._icon = this._iconObject.icon;
         }
         if(this._mode == ButtonMode.Common)
         {
            this.setState(UP);
         }
         this.opaque = true;
         if(!GRoot.touchScreen)
         {
            displayObject.addEventListener(MouseEvent.ROLL_OVER,this.__rollover);
            displayObject.addEventListener(MouseEvent.ROLL_OUT,this.__rollout);
         }
         this.addEventListener(GTouchEvent.BEGIN,this.__mousedown);
         this.addEventListener(GTouchEvent.END,this.__mouseup);
         this.addEventListener(GTouchEvent.CLICK,this.__click,false,1000);
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.setup_afterAdd(param1,param2);
         param1 = param1.Button[0];
         if(Boolean(param1))
         {
            _loc3_ = param1.@title;
            if(Boolean(_loc3_))
            {
               this.title = _loc3_;
            }
            _loc3_ = param1.@icon;
            if(Boolean(_loc3_))
            {
               this.icon = this.transformUrl(_loc3_,param2);
            }
            _loc3_ = param1.@selectedTitle;
            if(Boolean(_loc3_))
            {
               this.selectedTitle = _loc3_;
            }
            _loc3_ = param1.@selectedIcon;
            if(Boolean(_loc3_))
            {
               this.selectedIcon = this.transformUrl(_loc3_,param2);
            }
            _loc3_ = param1.@titleColor;
            if(Boolean(_loc3_))
            {
               this.titleColor = ToolSet.convertFromHtmlColor(_loc3_);
            }
            _loc3_ = param1.@titleFontSize;
            if(Boolean(_loc3_))
            {
               this.titleFontSize = parseInt(_loc3_);
            }
            if(param1.@sound.length() != 0)
            {
               this._sound = param1.@sound;
            }
            _loc3_ = param1.@volume;
            if(Boolean(_loc3_))
            {
               this._soundVolumeScale = parseInt(_loc3_) / 100;
            }
            _loc3_ = param1.@controller;
            if(Boolean(_loc3_))
            {
               this._relatedController = _parent.getController(param1.@controller);
            }
            else
            {
               this._relatedController = null;
            }
            this._pageOption.id = param1.@page;
            this.selected = param1.@checked == "true";
         }
      }
      
      private function __rollover(param1:Event) : void
      {
         if(!this._buttonController || !this._buttonController.hasPage(OVER))
         {
            return;
         }
         this._over = true;
         if(this.isDown)
         {
            return;
         }
         if(this.grayed && this._buttonController.hasPage(DISABLED))
         {
            return;
         }
         this.setState(this._selected ? SELECTED_OVER : OVER);
      }
      
      private function __rollout(param1:Event) : void
      {
         if(!this._buttonController || !this._buttonController.hasPage(OVER))
         {
            return;
         }
         this._over = false;
         if(this.isDown)
         {
            return;
         }
         if(this.grayed && this._buttonController.hasPage(DISABLED))
         {
            return;
         }
         this.setState(this._selected ? DOWN : UP);
      }
      
      private function __mousedown(param1:Event) : void
      {
         if(this._mode == ButtonMode.Common)
         {
            if(Boolean(this.grayed) && Boolean(this._buttonController) && this._buttonController.hasPage(DISABLED))
            {
               this.setState(SELECTED_DISABLED);
            }
            else
            {
               this.setState(DOWN);
            }
         }
         if(this._linkedPopup != null)
         {
            if(this._linkedPopup is Window)
            {
               Window(this._linkedPopup).toggleStatus();
            }
            else
            {
               this.root.togglePopup(this._linkedPopup,this);
            }
         }
      }
      
      private function __mouseup(param1:Event) : void
      {
         if(this._mode == ButtonMode.Common)
         {
            if(Boolean(this.grayed) && Boolean(this._buttonController) && this._buttonController.hasPage(DISABLED))
            {
               this.setState(DISABLED);
            }
            else if(this._over)
            {
               this.setState(OVER);
            }
            else
            {
               this.setState(UP);
            }
         }
         else if(Boolean(!this._over) && Boolean(this._buttonController) && (this._buttonController.selectedPage == OVER || this._buttonController.selectedPage == SELECTED_OVER))
         {
            this.setCurrentState();
         }
      }
      
      private function __click(param1:Event) : void
      {
         var _loc2_:PackageItem = null;
         var _loc3_:Sound = null;
         if(Boolean(this._sound))
         {
            _loc2_ = UIPackage.getItemByURL(this._sound);
            if(Boolean(_loc2_))
            {
               _loc3_ = _loc2_.owner.getSound(_loc2_);
               if(Boolean(_loc3_))
               {
                  GRoot.inst.playOneShotSound(_loc3_,this._soundVolumeScale);
               }
            }
         }
         if(this._mode == ButtonMode.Check)
         {
            if(this._changeStateOnClick)
            {
               this.selected = !this._selected;
               dispatchEvent(new StateChangeEvent(StateChangeEvent.CHANGED));
            }
         }
         else if(this._mode == ButtonMode.Radio)
         {
            if(this._changeStateOnClick && !this._selected)
            {
               this.selected = true;
               dispatchEvent(new StateChangeEvent(StateChangeEvent.CHANGED));
            }
         }
         else if(Boolean(this._relatedController))
         {
            this._relatedController.selectedPageId = this._pageOption.id;
         }
      }
   }
}

