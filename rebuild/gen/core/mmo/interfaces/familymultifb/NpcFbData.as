// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymultifb
{
   import mmo.interfaces.material.MaterialCommonData;
   
   public class NpcFbData
   {
      
      public static const Npc_FamilyFb_Data:Object = {
         "1":new NpcFbData(1,"林林奇",2000,"8:1:100"),
         "2":new NpcFbData(2,"诗诗",7000,"8:1:300"),
         "3":new NpcFbData(3,"杰伦",2000,"8:1:500")
      };
      
      public var id:int;
      
      public var npcName:String;
      
      public var fightPower:int;
      
      public var costs:MaterialCommonData;
      
      public function NpcFbData(param1:int, param2:String, param3:int, param4:String)
      {
         super();
         this.id = param1;
         this.npcName = param2;
         this.fightPower = param3;
         this.costs = new MaterialCommonData(param4);
      }
   }
}

