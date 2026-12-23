// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class DreamTeamClient
   {
      
      private static const extName:String = "DreamTeamExtension";
      
      public static const cmdLoadInitData:String = "41_0";
      
      public static const cmdLoadUserDreamTeamInfo:String = "41_1";
      
      public static const cmdEnterDreamTeam:String = "41_2";
      
      public static const cmdSetXiaoMeng:String = "41_3";
      
      public static const cmdSetFreeXiaoMeng:String = "41_4";
      
      public static const cmdDoSthToEvolution:String = "41_5";
      
      public static const cmdGetIrishDiamond:String = "41_6";
      
      public static const cmdGetIrishDiamondInfo:String = "41_7";
      
      public static const cmdGetXiaoMeng:String = "41_8";
      
      public static const cmdBuyXiaoMeng:String = "41_9";
      
      public static var instance:DreamTeamClient = new DreamTeamClient();
      
      public function DreamTeamClient()
      {
         super();
      }
      
      public function loadInitData() : void
      {
         this.sendXtMsg(cmdLoadInitData);
      }
      
      public function loadUserDreamTeamInfo() : void
      {
         this.sendXtMsg(cmdLoadUserDreamTeamInfo);
      }
      
      public function enterDreamTeam(param1:int) : void
      {
         this.sendXtMsg(cmdEnterDreamTeam,{"dti":param1});
      }
      
      public function setXiaoMeng(param1:int, param2:int) : void
      {
         this.sendXtMsg(cmdSetXiaoMeng,{
            "dti":param1,
            "pi":param2
         });
      }
      
      public function setFreeXiaoMeng(param1:int) : void
      {
         this.sendXtMsg(cmdSetFreeXiaoMeng,{"dti":param1});
      }
      
      public function doSthToEvolution(param1:int, param2:int, param3:Boolean) : void
      {
         this.sendXtMsg(cmdDoSthToEvolution,{
            "dti":param1,
            "si":param2,
            "iw":param3
         });
      }
      
      public function getIrishDiamond(param1:int, param2:int, param3:Boolean, param4:int) : void
      {
         this.sendXtMsg(cmdGetIrishDiamond,{
            "dti":param1,
            "d":param2,
            "is":param3,
            "ci":param4
         });
      }
      
      public function getIrishDiamondInfo(param1:int) : void
      {
         this.sendXtMsg(cmdGetIrishDiamondInfo,{"dti":param1});
      }
      
      public function getXiaoMeng(param1:int, param2:int) : void
      {
         this.sendXtMsg(cmdGetXiaoMeng,{
            "ci":param1,
            "dti":param2
         });
      }
      
      public function buyXiaoMeng(param1:int) : void
      {
         this.sendXtMsg(cmdBuyXiaoMeng,{"ci":param1});
      }
      
      private function sendXtMsg(param1:String, param2:Object = null) : void
      {
         SocketClient.instance.sendXtMessage(extName,param1,param2);
      }
   }
}

