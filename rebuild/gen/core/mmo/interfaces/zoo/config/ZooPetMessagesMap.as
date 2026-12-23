// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.zoo.config
{
   public class ZooPetMessagesMap
   {
      
      private static var _instance:ZooPetMessagesMap;
      
      private var petClothesMap:Array = [];
      
      public function ZooPetMessagesMap(param1:SingletonEnforcer)
      {
         super();
         this.init();
      }
      
      public static function get instance() : ZooPetMessagesMap
      {
         if(_instance == null)
         {
            _instance = new ZooPetMessagesMap(new SingletonEnforcer());
         }
         return _instance;
      }
      
      public function getPetClothIdById(param1:int, param2:int) : int
      {
         return this.petClothesMap[param1 - 1][param2 - 1];
      }
      
      public function getPetMovableById(param1:int, param2:int) : Boolean
      {
         return param2 > 1;
      }
      
      private function init() : void
      {
         this.petClothesMap[0] = [60001,60002,60003];
         this.petClothesMap[1] = [60004,60005,60006];
         this.petClothesMap[2] = [60007,60008,60009];
         this.petClothesMap[3] = [60010,60011,60012];
         this.petClothesMap[4] = [60013,60014,60015];
         this.petClothesMap[5] = [60019,60020,60021];
         this.petClothesMap[6] = [60022,60023,60024];
         this.petClothesMap[7] = [60025,60026,60027];
         this.petClothesMap[8] = [60028,60029,60030];
         this.petClothesMap[9] = [60031,60032,60033];
         this.petClothesMap[10] = [60034,60035,60036];
         this.petClothesMap[11] = [60037,60038,60039];
         this.petClothesMap[12] = [60040,60041,60042];
         this.petClothesMap[13] = [60043,60044,60045];
         this.petClothesMap[14] = [60046,60047,60048];
         this.petClothesMap[15] = [60049,60050,60051];
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
