// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.openablepackage
{
   import mmo.common.utils.dt.ClientXT;
   import mmo.loader.common.datastructures.HashMap;
   
   public class OpenablePackageClient extends ClientXT
   {
      
      private static const ERR_CODE_2_ERR_MSG:HashMap = new HashMap();
      
      public static const cmdGetPackView:String = "3_10_0";
      
      public static const cmdUseRandomPackage:String = "3_10_1";
      
      public static const cmdUseSelectPackage:String = "3_10_2";
      
      public function OpenablePackageClient()
      {
         super("",ERR_CODE_2_ERR_MSG);
         ERR_CODE_2_ERR_MSG.add(-1,"参数错误");
         ERR_CODE_2_ERR_MSG.add(-2,"领取失败");
         ERR_CODE_2_ERR_MSG.add(-4,"数量不足");
      }
      
      public function getPackageItemInfo(param1:int, param2:Function, param3:Boolean = true) : void
      {
         ClientXT.sendXtMessage(cmdGetPackView,param2,{"id":param1},param3,null,null,ERR_CODE_2_ERR_MSG);
      }
      
      public function useRandomPackage(param1:int, param2:int, param3:int, param4:Function) : void
      {
         ClientXT.sendXtMessage(cmdUseRandomPackage,param4,{
            "id":param1,
            "n":param2,
            "ci":param3
         },true,null,null,ERR_CODE_2_ERR_MSG);
      }
      
      public function useSelectPackage(param1:int, param2:String, param3:int, param4:Function) : void
      {
         ClientXT.sendXtMessage(cmdUseSelectPackage,param4,{
            "id":param1,
            "ch":param2,
            "ci":param3
         },true,null,null,ERR_CODE_2_ERR_MSG);
      }
   }
}

