// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.globalfunctions
{
   import mmo.common.Loading;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   
   public function forSvc(param1:*, param2:Function = null, param3:Boolean = true) : *
   {
      var keys:Array;
      var counterWrapper:Object = null;
      var svcs:Array = null;
      var value:* = param1;
      var callback:Function = param2;
      var lockScreen:Boolean = param3;
      var tryGetService:Function = function(param1:int, param2:*):void
      {
         var loadedService:Function = null;
         var index:int = param1;
         var key:* = param2;
         loadedService = function(param1:IService, param2:Object):void
         {
            svcs[index] = param1;
            gotServiceOk();
         };
         ServiceContainer.tryGetService(key,loadedService);
      };
      var gotServiceOk:Function = function():void
      {
         if((counterWrapper["v"] = counterWrapper["v"] - 1) > 0)
         {
            return;
         }
         if(lockScreen)
         {
            Loading.close();
         }
         if(callback.length == 0)
         {
            callback();
         }
         else
         {
            if(callback.length != 1)
            {
               throw new Error("Invalid callback params length.");
            }
            if(value is Array)
            {
               callback(svcs);
            }
            else
            {
               callback(svcs[0]);
            }
         }
      };
      if(callback == null)
      {
         return ServiceContainer.getService(value);
      }
      if(lockScreen)
      {
         Loading.show();
      }
      keys = value is Array ? value : [value];
      counterWrapper = {"v":keys.length};
      svcs = new Array(keys.length);
      keys.forEach(function(param1:*, param2:int, param3:Array):void
      {
         tryGetService(param2,param1);
      });
   }
}

