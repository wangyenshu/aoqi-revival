// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.model
{
   import com.adobe.utils.StringUtil;
   import mmo.common.utils.dt.EnumSupport;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class Pcv4Behalf
   {
      
      private static const ES:EnumSupport = new EnumSupport();
      
      private var _raceId:int;
      
      private var _outOfPrint:Boolean;
      
      private var _dicData:PetDictionaryDataItem;
      
      private var _gimmick:String = "";
      
      public function Pcv4Behalf()
      {
         super();
         ES.check();
      }
      
      public static function valuesFromDicItems(param1:Vector.<PetDictionaryDataItem>) : Vector.<Pcv4Behalf>
      {
         var _loc2_:Vector.<Pcv4Behalf> = new Vector.<Pcv4Behalf>(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc2_[_loc3_] = valueFromDicItem(param1[_loc3_]);
            _loc3_++;
         }
         return _loc2_;
      }
      
      public static function valueFromDicItem(param1:PetDictionaryDataItem) : Pcv4Behalf
      {
         ES.lock = false;
         var _loc2_:Pcv4Behalf = new Pcv4Behalf();
         _loc2_._raceId = param1.raceId;
         _loc2_._outOfPrint = StringUtil.isNullOrEmpty(param1.sendPlaceA);
         _loc2_._dicData = param1;
         ES.lock = true;
         return _loc2_;
      }
      
      public function get name() : String
      {
         return this._dicData.orgName;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get outOfPrint() : Boolean
      {
         return this._outOfPrint;
      }
      
      public function get dicData() : PetDictionaryDataItem
      {
         return this._dicData;
      }
      
      public function get gimmick() : String
      {
         return this._gimmick;
      }
      
      public function setGimmick(param1:String) : Pcv4Behalf
      {
         this._gimmick = param1;
         return this;
      }
   }
}

