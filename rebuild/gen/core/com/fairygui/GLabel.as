// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.ToolSet;
   
   public class GLabel extends GComponent
   {
      
      protected var _titleObject:GObject;
      
      protected var _iconObject:GObject;
      
      public function GLabel()
      {
         super();
      }
      
      override public function get icon() : String
      {
         if(this._iconObject != null)
         {
            return this._iconObject.icon;
         }
         return null;
      }
      
      override public function set icon(param1:String) : void
      {
         if(this._iconObject != null)
         {
            this._iconObject.icon = param1;
         }
         updateGear(7);
      }
      
      final public function get title() : String
      {
         if(Boolean(this._titleObject))
         {
            return this._titleObject.text;
         }
         return null;
      }
      
      public function set title(param1:String) : void
      {
         if(Boolean(this._titleObject))
         {
            this._titleObject.text = param1;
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
      
      public function set editable(param1:Boolean) : void
      {
         var _loc2_:GTextField = this.getTextField();
         if(Boolean(_loc2_) && _loc2_ is GTextInput)
         {
            _loc2_.asTextInput.editable = param1;
         }
      }
      
      public function get editable() : Boolean
      {
         var _loc1_:GTextField = this.getTextField();
         if(Boolean(_loc1_) && _loc1_ is GTextInput)
         {
            return _loc1_.asTextInput.editable;
         }
         return false;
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
            default:
               super.setProp(param1,param2);
         }
      }
      
      override protected function constructFromXML(param1:XML, param2:String) : void
      {
         super.constructFromXML(param1,param2);
         this._titleObject = getChild("title");
         this._iconObject = getChild("icon");
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:GTextField = null;
         super.setup_afterAdd(param1,param2);
         param1 = param1.Label[0];
         if(Boolean(param1))
         {
            _loc3_ = param1.@title;
            if(Boolean(_loc3_))
            {
               this.text = _loc3_;
            }
            _loc3_ = param1.@icon;
            if(Boolean(_loc3_))
            {
               this.icon = _loc3_;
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
            _loc4_ = this.getTextField();
            if(_loc4_ is GTextInput)
            {
               _loc3_ = param1.@prompt;
               if(Boolean(_loc3_))
               {
                  GTextInput(_loc4_).promptText = _loc3_;
               }
               _loc3_ = param1.@maxLength;
               if(Boolean(_loc3_))
               {
                  GTextInput(_loc4_).maxLength = parseInt(_loc3_);
               }
               _loc3_ = param1.@restrict;
               if(Boolean(_loc3_))
               {
                  GTextInput(_loc4_).restrict = _loc3_;
               }
               _loc3_ = param1.@password;
               if(Boolean(_loc3_))
               {
                  GTextInput(_loc4_).password = _loc3_ == "true";
               }
            }
         }
      }
   }
}

