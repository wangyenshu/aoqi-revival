// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.fb
{
   public class FairyFbDefine
   {
      
      public static const NORMAL_FB_NAME:String = "普通";
      
      public static const COMMUNITY_FB_NAME:String = "运营";
      
      public static const TECHNIQUE_FB_NAME:String = "英雄";
      
      public static const BAI_TIAN_FB_NAME:String = "百田";
      
      public static const ON_LINE:String = "是";
      
      public static const NO_ON_LINE:String = "否";
      
      private var _fbId:int;
      
      private var _fbName:String;
      
      private var _desc:String;
      
      private var _preFbs:Array;
      
      private var _type:String;
      
      private var _fbBgId:int;
      
      private var _isOnline:Boolean;
      
      private var _fightPower:int;
      
      private var _team:Array;
      
      private var _helpMethod:String;
      
      public function FairyFbDefine(param1:int, param2:String, param3:int, param4:String, param5:String, param6:String, param7:String, param8:int, param9:String, param10:String)
      {
         super();
         this._fbId = param1;
         this._fbName = param2;
         this._desc = param4;
         this._fbBgId = param3;
         this._preFbs = param5.split("#");
         this._type = param6;
         this._isOnline = param7 == ON_LINE ? true : false;
         this._fightPower = param8;
         this._team = param9.split(",");
         this._helpMethod = param10;
      }
      
      public function get fbId() : int
      {
         return this._fbId;
      }
      
      public function get fbName() : String
      {
         return this._fbName;
      }
      
      public function get helpMethod() : String
      {
         return this._helpMethod;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get fbBgId() : int
      {
         return this._fbBgId;
      }
      
      public function get fightPower() : int
      {
         return this._fightPower;
      }
      
      public function get type() : String
      {
         return this._type;
      }
      
      public function get starLv() : int
      {
         return 1;
      }
      
      public function get preFb() : Array
      {
         return this._preFbs;
      }
      
      public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function get team() : Array
      {
         return this._team;
      }
   }
}

