// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.title
{
   public class TitleItem
   {
      
      public static const OwnTimeDescs:Array = ["永久","天","VIP时效内有效","特定结束时间","师徒","百星会员时效内有效"];
      
      private var _titleName:String;
      
      private var _titleLev:int;
      
      private var _titleDesc:String;
      
      private var _titleIsVip:Boolean;
      
      private var _titleId:int;
      
      private var _ownTimeType:int;
      
      private var _fullProgress:int;
      
      private var _needSpecialView:Boolean;
      
      private var _titleType:int;
      
      private var _titleDays:String;
      
      private var _needShowWhenGet:Boolean;
      
      private var _colors:String;
      
      private var _isNeed2Show:Boolean;
      
      private var _isNonexistent:Boolean;
      
      public function TitleItem(param1:int, param2:String, param3:int, param4:int, param5:String, param6:int, param7:int, param8:Boolean, param9:Boolean, param10:String, param11:Boolean = true, param12:String = "", param13:Boolean = true, param14:Boolean = false)
      {
         super();
         this._titleId = param1;
         this._titleName = param2;
         this._titleLev = param4;
         this._titleDesc = param5;
         this._ownTimeType = param6;
         this._titleIsVip = param9;
         this._fullProgress = param7;
         this._titleType = param3;
         this._needSpecialView = param8;
         this._titleDays = param10;
         this._needShowWhenGet = param11;
         this._colors = param12;
         this._isNeed2Show = param13;
         this._isNonexistent = param14;
      }
      
      public function get isNeed2Show() : Boolean
      {
         return this._isNeed2Show;
      }
      
      public function get titleName() : String
      {
         return this._titleName;
      }
      
      public function get titleLev() : int
      {
         return this._titleLev;
      }
      
      public function get titleDesc() : String
      {
         return this._titleDesc;
      }
      
      public function get titleIsVip() : Boolean
      {
         return this._titleIsVip;
      }
      
      public function get titleId() : int
      {
         return this._titleId;
      }
      
      public function get ownTimeType() : int
      {
         return this._ownTimeType;
      }
      
      public function getOwnTimeDesc(param1:int) : String
      {
         if(param1 == 1)
         {
            return this._titleDays + OwnTimeDescs[param1];
         }
         if(param1 == 3 || param1 == 4)
         {
            return this._titleDays;
         }
         return OwnTimeDescs[param1];
      }
      
      public function get fullProgress() : int
      {
         return this._fullProgress;
      }
      
      public function get needSpecialView() : Boolean
      {
         return this._needSpecialView;
      }
      
      public function get titleType() : int
      {
         return this._titleType;
      }
      
      public function get needShowWhenGet() : Boolean
      {
         return this._needShowWhenGet;
      }
      
      public function get colors() : String
      {
         return this._colors;
      }
      
      public function get isNonexistent() : Boolean
      {
         return this._isNonexistent;
      }
   }
}

