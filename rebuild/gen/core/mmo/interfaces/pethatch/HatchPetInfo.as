// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pethatch
{
   import mmo.region.Translator;
   
   public class HatchPetInfo
   {
      
      private var _sName:String;
      
      private var _nRaceId:int;
      
      private var _nGift:int;
      
      private var _nLocation:int;
      
      public function HatchPetInfo()
      {
         super();
      }
      
      public static function parse(param1:Object) : HatchPetInfo
      {
         var _loc2_:HatchPetInfo = new HatchPetInfo();
         _loc2_._sName = String(param1.n);
         _loc2_._nRaceId = int(param1.r);
         _loc2_._nGift = int(param1.gt);
         _loc2_._nLocation = int(param1.p);
         return _loc2_;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._sName);
      }
      
      public function get raceId() : int
      {
         return this._nRaceId;
      }
      
      public function get gift() : int
      {
         return this._nGift;
      }
      
      public function get location() : int
      {
         return this._nLocation;
      }
   }
}

