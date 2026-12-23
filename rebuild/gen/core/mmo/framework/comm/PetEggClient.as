// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   public class PetEggClient
   {
      
      private static var _instance:PetEggClient;
      
      private static var extensionName:String = "PJXExtension";
      
      public static const RSPN_HATCH_OUT:String = "2_1_3";
      
      public static const CMD_PICK_HATCHED_EGG:String = "2_1_J";
      
      public static const CMD_GET_HATCH_INFOS:String = "2_1_K";
      
      public static const CMD_HATCH_EGG:String = "2_1_L";
      
      public static const CMD_CANCEL_HATCH:String = "2_1_M";
      
      public static const CMD_ACCELERATE_HATCH:String = "2_1_N";
      
      public function PetEggClient()
      {
         super();
      }
      
      public static function get instance() : PetEggClient
      {
         if(_instance == null)
         {
            _instance = new PetEggClient();
         }
         return _instance;
      }
      
      public function getHatchInfo() : void
      {
         this.sendXtMessage(CMD_GET_HATCH_INFOS,null);
      }
      
      public function startHatch(param1:int, param2:int) : void
      {
         this.sendXtMessage(CMD_HATCH_EGG,{
            "pi":param1,
            "hi":param2
         });
      }
      
      public function pickHatchedEgg(param1:int) : void
      {
         this.sendXtMessage(CMD_PICK_HATCHED_EGG,{"hi":param1});
      }
      
      public function cancelHatchingEgg(param1:int) : void
      {
         this.sendXtMessage(CMD_CANCEL_HATCH,{"hi":param1});
      }
      
      public function accelerateHatch(param1:int) : void
      {
         this.sendXtMessage(CMD_ACCELERATE_HATCH,{"hi":param1});
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(extensionName,param1,param2);
      }
   }
}

