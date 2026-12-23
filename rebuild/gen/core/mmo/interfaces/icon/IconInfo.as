// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.icon
{
   import flash.display.InteractiveObject;
   
   public class IconInfo
   {
      
      private var _key:String = null;
      
      private var _icon:InteractiveObject = null;
      
      private var _priority:int = 0;
      
      private var _tips:String = null;
      
      private var _row:int = 0;
      
      private var _fixWidth:int;
      
      public function IconInfo(param1:String = null, param2:InteractiveObject = null, param3:int = 0, param4:String = null, param5:int = 0, param6:int = -1)
      {
         super();
         this._key = param1;
         this._icon = param2;
         this._priority = param3;
         this._tips = param4;
         this._row = param5;
         this._fixWidth = param6;
      }
      
      public function isFixWidthValidate() : Boolean
      {
         return this._fixWidth != -1;
      }
      
      public function set fixWidth(param1:int) : void
      {
         this._fixWidth = param1;
      }
      
      public function get fixWidth() : int
      {
         return this._fixWidth;
      }
      
      public function get key() : String
      {
         return this._key;
      }
      
      public function set key(param1:String) : void
      {
         this._key = param1;
      }
      
      public function get icon() : InteractiveObject
      {
         return this._icon;
      }
      
      public function set icon(param1:InteractiveObject) : void
      {
         this._icon = param1;
      }
      
      public function get priority() : int
      {
         return this._priority;
      }
      
      public function set priority(param1:int) : void
      {
         this._priority = param1;
      }
      
      public function get tips() : String
      {
         return this._tips;
      }
      
      public function set tips(param1:String) : void
      {
         this._tips = param1;
      }
      
      public function get row() : int
      {
         return this._row;
      }
      
      public function set row(param1:int) : void
      {
         this._row = param1;
      }
   }
}

