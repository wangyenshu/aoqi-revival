// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.land.data
{
   public class AreaNameConstan
   {
      
      private static var _instance:AreaNameConstan = null;
      
      private var areaNamesMap:Array = [];
      
      public function AreaNameConstan(param1:SingletonEnforcer)
      {
         super();
         this.init();
      }
      
      public static function get instance() : AreaNameConstan
      {
         if(_instance == null)
         {
            _instance = new AreaNameConstan(new SingletonEnforcer());
         }
         return _instance;
      }
      
      private function init() : void
      {
         this.areaNamesMap[1] = {
            "id":1,
            "name":"aixiscene",
            "award":1
         };
         this.areaNamesMap[2] = {
            "id":2,
            "name":"suolide",
            "award":1
         };
         this.areaNamesMap[3] = {
            "id":3,
            "name":"siwude",
            "award":1
         };
         this.areaNamesMap[4] = {
            "id":4,
            "name":"woerte",
            "award":1
         };
         this.areaNamesMap[5] = {
            "id":5,
            "name":"feier",
            "award":1
         };
         this.areaNamesMap[6] = {
            "id":6,
            "name":"haiwen",
            "award":1
         };
         this.areaNamesMap[7] = {
            "id":7,
            "name":"leiming",
            "award":1
         };
         this.areaNamesMap[8] = {
            "id":8,
            "name":"bite",
            "award":1
         };
         this.areaNamesMap[9] = {
            "id":9,
            "name":"spacetimechallenge",
            "award":0
         };
         this.areaNamesMap[10] = {
            "id":10,
            "name":"temple",
            "award":1
         };
         this.areaNamesMap[11] = {
            "id":11,
            "name":"maintown1",
            "award":0
         };
         this.areaNamesMap[12] = {
            "id":12,
            "name":"maintown2",
            "award":0
         };
         this.areaNamesMap[13] = {
            "id":13,
            "name":"fastclub",
            "award":0
         };
         this.areaNamesMap[14] = {
            "id":14,
            "name":"yabistudy",
            "award":0
         };
         this.areaNamesMap[15] = {
            "id":15,
            "name":"helloschool",
            "award":0
         };
         this.areaNamesMap[16] = {
            "id":16,
            "name":"starland",
            "award":0
         };
         this.areaNamesMap[17] = {
            "id":17,
            "name":"jungle",
            "award":0
         };
         this.areaNamesMap[18] = {
            "id":18,
            "name":"library",
            "award":0
         };
         this.areaNamesMap[19] = {
            "id":19,
            "name":"bluesquare",
            "award":0
         };
         this.areaNamesMap[20] = {
            "id":20,
            "name":"yishuzhidu",
            "award":1
         };
         this.areaNamesMap[21] = {
            "id":21,
            "name":"inventisland",
            "award":1
         };
         this.areaNamesMap[22] = {
            "id":22,
            "name":"hami",
            "award":1
         };
         this.areaNamesMap[23] = {
            "id":23,
            "name":"aolafight",
            "award":1
         };
         this.areaNamesMap[24] = {
            "id":24,
            "name":"fightspace",
            "award":1
         };
         this.areaNamesMap[25] = {
            "id":25,
            "name":"emptyspace",
            "award":1
         };
         this.areaNamesMap[26] = {
            "id":26,
            "name":"giantcordillera",
            "award":1
         };
         this.areaNamesMap[27] = {
            "id":27,
            "name":"krf",
            "award":1
         };
         this.areaNamesMap[28] = {
            "id":28,
            "name":"mantenxiagu",
            "award":1
         };
         this.areaNamesMap[29] = {
            "id":29,
            "name":"starsea",
            "award":1
         };
         this.areaNamesMap[30] = {
            "id":30,
            "name":"diamondisland",
            "award":1
         };
      }
      
      public function getAreaNameById(param1:int) : String
      {
         if(this.areaNamesMap[param1] == null)
         {
            return "";
         }
         return this.areaNamesMap[param1].name;
      }
      
      public function getIdByAreaName(param1:String) : int
      {
         var _loc2_:int = 1;
         while(_loc2_ < this.areaNamesMap.length)
         {
            if(this.areaNamesMap[_loc2_].name == param1)
            {
               return this.areaNamesMap[_loc2_].id;
            }
            _loc2_++;
         }
         return 0;
      }
      
      public function getIsAwardById(param1:int) : Boolean
      {
         if(this.areaNamesMap[param1] == null)
         {
            return false;
         }
         return this.areaNamesMap[param1].award == 1 ? true : false;
      }
      
      public function getAreaInfoById(param1:int) : Object
      {
         return this.areaNamesMap[param1];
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
