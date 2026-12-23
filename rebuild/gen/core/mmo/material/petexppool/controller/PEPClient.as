// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.petexppool.controller
{
   import mmo.common.utils.dt.ClientXT;
   
   public class PEPClient extends ClientXT
   {
      
      private static const CMD_GET_INFO:String = "2_45_0";
      
      private static const CMD_CONVERT:String = "2_45_1";
      
      private static const CMD_LEVEL_UP:String = "2_45_2";
      
      public function PEPClient()
      {
         super(null,{"-5":"每日最多转换10亿经验"});
      }
      
      public function getInfo(param1:Function) : void
      {
         this.request(CMD_GET_INFO,param1);
      }
      
      public function switchExp(param1:*, param2:Function) : void
      {
         this.request(CMD_CONVERT,param2,param1);
      }
      
      public function levelUp(param1:*, param2:Function) : void
      {
         this.request(CMD_LEVEL_UP,param2,param1);
      }
   }
}

