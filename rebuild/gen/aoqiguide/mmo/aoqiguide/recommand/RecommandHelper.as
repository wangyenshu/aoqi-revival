// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   import mmo.common.ProgressFullSprite;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   
   public class RecommandHelper
   {
      
      private static var _instance:RecommandHelper;
      
      private var _formationArr:Array = [];
      
      private var _callback:Function = null;
      
      private const cmd_GetInfo:String = "37_301_0";
      
      public function RecommandHelper()
      {
         super();
      }
      
      public static function get instance() : RecommandHelper
      {
         if(_instance == null)
         {
            _instance = new RecommandHelper();
         }
         return _instance;
      }
      
      public function cmdGetInfo(param1:Function = null) : void
      {
         ProgressFullSprite.show(false);
         this._callback = param1;
         SocketClient.instance.addEventListener(this.cmd_GetInfo,this.onGetInfo);
         SocketClient.instance.sendXtMessage("ActivityExtension",this.cmd_GetInfo,{});
      }
      
      private function onGetInfo(param1:SocketClientEvent) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         SocketClient.instance.removeEventListener(this.cmd_GetInfo,this.onGetInfo);
         ProgressFullSprite.close();
         var _loc2_:Array = param1.params.lst;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.uid);
            if(_loc4_ <= 10)
            {
               this._formationArr[_loc4_ - 1] = RecommandFormation.parseFormationInfo(_loc3_);
            }
         }
         if(this._callback != null)
         {
            this._callback.apply();
         }
      }
      
      public function get formationArr() : Array
      {
         return this._formationArr;
      }
   }
}

