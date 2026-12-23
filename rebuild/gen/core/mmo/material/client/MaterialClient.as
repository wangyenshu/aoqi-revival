// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.client
{
   import mmo.framework.comm.SocketClient;
   
   public class MaterialClient
   {
      
      private static var _instance:MaterialClient;
      
      private static const extName:String = "MaterialExtension";
      
      public static const onMaterialAmountUpdated:String = "3_0";
      
      public static const onMaterialReachMax:String = "3_1";
      
      public static const cmdUseMaterial:String = "3_1_0";
      
      public static const cmdLoadAllUserMaterialData:String = "3_11";
      
      public static const cmdLoadUserClothes:String = "3_0_0";
      
      public static const cmdGetUserWearingClothes:String = "3_0_1";
      
      public static const cmdGetBatchUserWearingClothes:String = "3_0_7";
      
      public static const cmdUpdateWearingClothes:String = "3_0_3";
      
      public static const cmdUpdateAddictionalClothes:String = "3_0_4";
      
      public static const cmdUpdateSuits:String = "3_0_8";
      
      public static const cmdUpdateSuitsName:String = "3_0_9";
      
      public static const cmdUpdateSuitsId:String = "3_0_10";
      
      public static const onUserMCountOpenChanged:String = "3_2_0";
      
      public static const cmdSwitchUserMCount:String = "3_2_1";
      
      public static const onMaterialReachMaxToMail:String = "3_102";
      
      public function MaterialClient()
      {
         super();
      }
      
      public static function get instance() : MaterialClient
      {
         if(_instance == null)
         {
            _instance = new MaterialClient();
         }
         return _instance;
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(extName,param1,param2);
      }
      
      public function useMaterial(param1:int, param2:int, param3:int, param4:Array) : void
      {
         this.sendXtMessage(cmdUseMaterial,{
            "t":param1,
            "id":param2,
            "n":param3,
            "ext":param4
         });
      }
      
      public function loadUserClothes() : void
      {
         this.sendXtMessage(cmdLoadUserClothes,{});
      }
      
      public function getUserWearingClothes(param1:String = null, param2:String = null) : void
      {
         if(param1 == "")
         {
            this.sendXtMessage(cmdGetUserWearingClothes,{"nn":param2});
            return;
         }
         if(param1 == null)
         {
            param1 = SocketClient.instance.myUserName;
         }
         this.sendXtMessage(cmdGetUserWearingClothes,{"did":param1});
      }
      
      public function getBatchUserWearingClothes(param1:String) : void
      {
         this.sendXtMessage(cmdGetBatchUserWearingClothes,{"dids":param1});
      }
      
      public function updateCustomizeSuit(param1:int, param2:int, param3:String) : void
      {
         this.sendXtMessage(cmdUpdateSuits,{
            "si":param1 + 1,
            "st":param2,
            "cis":param3
         });
      }
      
      public function updateCustomizeSuitName(param1:int, param2:String) : void
      {
         this.sendXtMessage(cmdUpdateSuitsName,{
            "si":param1 + 1,
            "sn":param2
         });
      }
      
      public function updateCurCustomizeSuitId(param1:int) : void
      {
         this.sendXtMessage(cmdUpdateSuitsId,{"si":param1 + 1});
      }
      
      public function updateWearingClothes(param1:Array, param2:String, param3:int) : void
      {
         this.sendXtMessage(cmdUpdateWearingClothes,{
            "cidw":param1,
            "cidt":param2,
            "st":param3
         });
      }
      
      public function updateAddictionalClothes(param1:String) : void
      {
         this.sendXtMessage(cmdUpdateAddictionalClothes,{"ac":param1});
      }
      
      public function switchUserMCount(param1:int, param2:Boolean) : void
      {
         this.sendXtMessage(cmdSwitchUserMCount,{
            "id":param1,
            "o":param2
         });
      }
      
      public function loadAllUserMaterialData() : void
      {
         this.sendXtMessage(cmdLoadAllUserMaterialData,{});
      }
   }
}

