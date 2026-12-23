// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petfb
{
   public class FBTreasurePetDefine
   {
      
      public var raceId:int;
      
      public var fightId:int;
      
      public var cnName:String;
      
      public var rangeLow:int;
      
      public var rangeHigh:int;
      
      public var faceId:int;
      
      public function FBTreasurePetDefine(param1:int, param2:int, param3:String, param4:String, param5:int = -1)
      {
         super();
         this.raceId = param1;
         this.fightId = param2;
         this.cnName = param3;
         var _loc6_:Array = param4.split("-");
         this.rangeLow = int(_loc6_[0]);
         this.rangeHigh = int(_loc6_[1]);
         if(param5 == -1)
         {
            this.faceId = this.raceId;
         }
         else
         {
            this.faceId = param5;
         }
      }
   }
}

