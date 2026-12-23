// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.achievement
{
   public class AchievementDefine
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _points:int;
      
      private var _bonusDesc:String;
      
      private var _wideKind:int;
      
      private var _middleKind:int;
      
      private var _smallKind:int;
      
      private var _num:int;
      
      private var _item:Array;
      
      private var _progress:Array;
      
      private var _preId:int;
      
      private var _honour:Boolean;
      
      public function AchievementDefine(param1:XML)
      {
         var _loc2_:* = undefined;
         super();
         this._id = param1.@id;
         this._name = param1.@name;
         this._desc = param1.@desc;
         this._points = param1.@points;
         this._bonusDesc = param1.@bonusDesc;
         this._wideKind = param1.@wideKind;
         this._middleKind = (_loc2_ = param1.@middleKind) == "" ? -1 : int(_loc2_);
         this._smallKind = param1.@smallKind;
         this._num = param1.@num;
         this._item = String(param1.@item).split(",");
         this._progress = String(param1.@progress).split(",");
         this._preId = (_loc2_ = param1.@preId) == "" ? -1 : int(_loc2_);
         this._honour = !((_loc2_ = param1.@honour) == "" || _loc2_ == "0");
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get points() : int
      {
         return this._points;
      }
      
      public function get bonusDesc() : String
      {
         return this._bonusDesc;
      }
      
      public function get wideKind() : int
      {
         return this._wideKind;
      }
      
      public function get middleKind() : int
      {
         return this._middleKind;
      }
      
      public function get smallKind() : int
      {
         return this._smallKind;
      }
      
      public function get num() : int
      {
         return this._num;
      }
      
      public function get item() : Array
      {
         return this._item;
      }
      
      public function get progress() : Array
      {
         return this._progress;
      }
      
      public function get preId() : int
      {
         return this._preId;
      }
      
      public function get honour() : Boolean
      {
         return this._honour;
      }
   }
}

