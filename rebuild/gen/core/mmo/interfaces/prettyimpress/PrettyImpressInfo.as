// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.prettyimpress.word.WordsHelper;
   
   public class PrettyImpressInfo
   {
      
      public static const MAX_CHAR_CNT:int = 16;
      
      public static const INIT_ID:int = -1;
      
      private var _id:int;
      
      private var _impressContent:String;
      
      private var _authorUserName:String;
      
      private var _authorNickName:String;
      
      private var _writeDate:Date;
      
      private var _isAnonymous:Boolean;
      
      private var _wordStyleType:int;
      
      public var hadRead:Boolean;
      
      public function PrettyImpressInfo(param1:int, param2:String, param3:String, param4:String, param5:Date, param6:Boolean, param7:int, param8:Boolean)
      {
         super();
         this._id = param1;
         this._impressContent = param2;
         this._authorUserName = param3;
         this._authorNickName = param4;
         this._writeDate = param5;
         this._isAnonymous = param6;
         this._wordStyleType = param7;
         this.hadRead = param8;
      }
      
      public static function getSimpleImpressInfo(param1:String, param2:int) : PrettyImpressInfo
      {
         return new PrettyImpressInfo(0,param1,"","",null,false,param2,false);
      }
      
      public function clone() : PrettyImpressInfo
      {
         return new PrettyImpressInfo(this._id,this._impressContent,this._authorUserName,this._authorNickName,this._writeDate,this._isAnonymous,this._wordStyleType,this.hadRead);
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get impressContent() : String
      {
         return this._impressContent;
      }
      
      public function get authorUserName() : String
      {
         return this._authorUserName;
      }
      
      public function get authorNickName() : String
      {
         return this._authorNickName;
      }
      
      public function get writeDate() : Date
      {
         return this._writeDate;
      }
      
      public function get isAnonymous() : Boolean
      {
         return this._isAnonymous;
      }
      
      public function get wordStyleType() : int
      {
         return this._wordStyleType;
      }
      
      public function get isSystemGiveImpress() : Boolean
      {
         var _loc1_:IPrettyImpressService = ServiceContainer.getService(IPrettyImpressService);
         var _loc2_:* = _loc1_.getSystemImpressIds();
         return _loc2_.indexOf(this._wordStyleType) != -1;
      }
      
      public function get contentByteLength() : int
      {
         return int(WordsHelper.getStringByteLength(this._impressContent));
      }
   }
}

