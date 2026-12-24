// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.helper
{
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.ProgressFullSprite;
   import mmo.loader.scheduler.ResScheduler;
   
   public class AQGDateHelper
   {
      
      private static const EXT_ID:int = 6;
      
      public function AQGDateHelper()
      {
         super();
      }
      
      public static function doHandleIsInTimePeriod(param1:Function) : void
      {
         param1.apply(null,[false]);
      }
      
      public static function getDateStr(param1:Function) : void
      {
         var doCllback:Function = null;
         var callback:Function = param1;
         doCllback = function(param1:String):void
         {
            var _loc2_:Class = getDefinitionByName(param1) as Class;
            var _loc3_:* = new _loc2_();
            var _loc4_:String = _loc3_.getDateStr(EXT_ID);
            callback.apply(null,[_loc4_]);
         };
         initRunSeriesDate(doCllback);
      }
      
      private static function initRunSeriesDate(param1:Function) : void
      {
         var className:String = null;
         var callback:Function = param1;
         className = "mmo.interact.ext.activity20140530.runseriesdate.RunSeriesDate";
         if(ApplicationDomain.currentDomain.hasDefinition(className))
         {
            callback.apply(null,[className]);
         }
         else
         {
            ProgressFullSprite.show();
            ResScheduler.getResource("interactext/activity20140530/runseriesdate/runseriesdate",function(param1:*):void
            {
               ProgressFullSprite.close();
               callback.apply(null,[className]);
            });
         }
      }
   }
}

