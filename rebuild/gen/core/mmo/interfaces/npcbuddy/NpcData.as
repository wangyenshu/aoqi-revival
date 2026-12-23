// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.npcbuddy
{
   public class NpcData
   {
      
      public var npcId:int;
      
      public var npcScene:String;
      
      public var pior:int;
      
      public var npcSceneDesc:String;
      
      public var likeGift:Array;
      
      public var blessType:int;
      
      public var blessDesc:String;
      
      public var blessName:String;
      
      public var blessTimes:int;
      
      public var fightPowerLow:int;
      
      public var fightPowerHigh:int;
      
      public var giftTalks:Array;
      
      public var fightTalks:Array;
      
      public var blessTalks:Array;
      
      public var workTalks:Array;
      
      public var letterTalks:Array;
      
      public var bufferMcType:int;
      
      public var exchangeCosts:Array;
      
      public var exchangeDesc:Array;
      
      public var defaultTalk:String;
      
      public var trainPets:Array;
      
      public var bufferItemCnt:Array;
      
      public function NpcData()
      {
         super();
      }
      
      public static function parseObj(param1:Object) : NpcData
      {
         var _loc2_:NpcData = new NpcData();
         _loc2_.npcId = param1.id;
         _loc2_.npcScene = param1.npcScene;
         _loc2_.pior = int(param1.pior);
         _loc2_.npcSceneDesc = param1.npcSceneDesc;
         _loc2_.likeGift = param1.likeGift;
         _loc2_.blessType = param1.blessType;
         _loc2_.blessDesc = param1.blessDesc;
         _loc2_.blessTimes = param1.blessTimes;
         _loc2_.blessName = param1.blessName;
         _loc2_.fightPowerLow = param1.npcFPowerLow;
         _loc2_.fightPowerHigh = param1.npcFPowerHigh;
         _loc2_.giftTalks = param1.giftTalks;
         _loc2_.fightTalks = param1.fightTalks;
         _loc2_.blessTalks = param1.blessTalks;
         _loc2_.workTalks = param1.workTalks;
         _loc2_.bufferMcType = param1.bufferMcType;
         _loc2_.letterTalks = param1.letterTalks;
         _loc2_.exchangeCosts = parseArrToInt(String(param1.exchangeCost).split(","));
         _loc2_.exchangeDesc = String(param1.exchangeDesc).split(",");
         _loc2_.defaultTalk = param1.defaultTalk;
         _loc2_.trainPets = param1.trainPets;
         _loc2_.bufferItemCnt = param1.bufferItemCnt;
         return _loc2_;
      }
      
      private static function parseArrToInt(param1:Array) : Array
      {
         var _loc2_:* = 0;
         while(_loc2_ < param1.length)
         {
            param1[_loc2_] = int(param1[_loc2_]);
            _loc2_++;
         }
         return param1;
      }
      
      public function getDescByLvl(param1:int) : String
      {
         var _loc2_:int = int(param1 / 10);
         if(_loc2_ < 1)
         {
            _loc2_ = 1;
         }
         if(_loc2_ > 5)
         {
            _loc2_ = 5;
         }
         return this.blessDesc.replace("$",this.bufferItemCnt[_loc2_ - 1]);
      }
   }
}

