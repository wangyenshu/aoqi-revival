// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import mmo.common.DateUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.region.RegionInfo;
   import mmo.region.Translator;
   
   public class Clothes extends Material
   {
      
      private var _parts:Array;
      
      private var _fileName:String;
      
      private var _suitId:String;
      
      private var _clothNo:String;
      
      private var _wearVipLimit:int;
      
      private var _kingPower:int;
      
      private var _clothType:int;
      
      private var _outputType:int;
      
      private var _exchangeId:int;
      
      private var _clothAvatarType:int;
      
      private var _productionYear:int;
      
      private var _gainWayParams:String;
      
      private var _modelType:int;
      
      private var _onlineDateStr:String;
      
      private var _hideBodyParts:String;
      
      public function Clothes(param1:int, param2:String, param3:int, param4:int, param5:Boolean, param6:Boolean, param7:String = "", param8:String = "", param9:int = 0, param10:int = 0, param11:int = 0, param12:int = 0, param13:int = -1, param14:int = 0, param15:String = "2018", param16:String = "", param17:String = "", param18:String = "")
      {
         super(param1,MaterialTypes.CLOTHES,RegionInfo.isChinaTaiwan ? Translator.replaceAll(param2,{"发":"髪"}) : param2,param3,param4,param5,1,param6,1,RegionInfo.isChinaTaiwan ? Translator.replaceAll(param8,{"发":"髪"}) : param8,param18);
         this._suitId = param7;
         this._wearVipLimit = param3;
         this.generateNo();
         this._kingPower = param9;
         this._clothType = param10;
         this._outputType = param11;
         this._exchangeId = param12;
         this._clothAvatarType = param13;
         this._gainWayParams = param17;
         this._modelType = param14;
         this._onlineDateStr = param15;
         this._productionYear = int(String(param15).substr(0,4));
         this._hideBodyParts = param16;
      }
      
      private static function compileMe() : void
      {
         var _loc1_:ClothesParts = null;
         var _loc2_:ClothesSuit = null;
         var _loc3_:ClothesServiceEvent = null;
      }
      
      public function get wearVipLimit() : int
      {
         return this._wearVipLimit;
      }
      
      private function generateNo() : void
      {
         this._clothNo = this.clothesId.toString();
         var _loc1_:* = 6 - this._clothNo.length;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this._clothNo = "0" + this._clothNo;
            _loc2_++;
         }
         this._clothNo = "a" + this._clothNo;
      }
      
      public function get clothesId() : int
      {
         return this.id;
      }
      
      public function get parts() : Array
      {
         return this._parts;
      }
      
      public function set parts(param1:Array) : *
      {
         this._parts = param1;
      }
      
      public function get fileName() : String
      {
         return this._fileName;
      }
      
      public function set fileName(param1:String) : *
      {
         this._fileName = param1;
      }
      
      public function get suitId() : String
      {
         return this._suitId;
      }
      
      public function get clothNo() : String
      {
         return this._clothNo;
      }
      
      public function get kingPower() : int
      {
         return this._kingPower;
      }
      
      public function get clothType() : int
      {
         return this._clothType;
      }
      
      public function get outputType() : int
      {
         return this._outputType;
      }
      
      public function get exchangeId() : int
      {
         return this._exchangeId;
      }
      
      public function get clothAvatarType() : int
      {
         return this._clothAvatarType;
      }
      
      public function get productionYear() : int
      {
         return this._productionYear;
      }
      
      override public function get isOnline() : Boolean
      {
         if(this._onlineDateStr.length <= 4)
         {
            return true;
         }
         if(this._onlineDateStr.indexOf("/") != -1)
         {
            return DateUtil.getServerTimeInMS() > new Date(this._onlineDateStr).getTime();
         }
         return DateUtil.getServerTimeInMS() > DateUtil.parseDate(this._onlineDateStr).getTime();
      }
      
      public function get gainWayParams() : String
      {
         return this._gainWayParams;
      }
      
      public function get modelType() : int
      {
         return this._modelType;
      }
      
      public function get hideBodyParts() : String
      {
         return this._hideBodyParts;
      }
   }
}

