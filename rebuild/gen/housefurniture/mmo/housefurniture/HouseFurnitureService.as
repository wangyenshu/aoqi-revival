// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the house scene asks this service for the house's class before its init has run (the 2014 table has no such service to start it): its configuration is made when first needed.
package mmo.housefurniture
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.house.IHouseFurnitureService;
   
   public class HouseFurnitureService extends EventDispatcher implements IHouseFurnitureService
   {
      
      private var _config:HouseFurnitureConfig;
      
      public function HouseFurnitureService()
      {
         super();
      }
      
      public function init() : void
      {
         this._config = new HouseFurnitureConfig();
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      public function getSceneClass(param1:String, param2:Object = null) : Class
      {
         if(this._config == null)
         {
            this._config = new HouseFurnitureConfig();
         }
         var _loc3_:String = this._config.OjbExtSceneMap[param1];
         if(_loc3_ == null || _loc3_ == "")
         {
            if(param1 == "home")
            {
               _loc3_ = param2 as String;
            }
            else
            {
               _loc3_ = param1;
            }
         }
         if(this._config.ObjSceneClsData.hasOwnProperty(_loc3_))
         {
            return this._config.ObjSceneClsData[_loc3_];
         }
         return null;
      }
   }
}

