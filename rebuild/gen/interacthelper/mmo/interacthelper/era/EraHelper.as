// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.era
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   
   public class EraHelper
   {
      
      public function EraHelper()
      {
         super();
      }
      
      public static function add(param1:Sprite, param2:int, param3:Number, param4:Number, param5:ApplicationDomain = null, param6:Boolean = true) : void
      {
         DisplayUtil.clearContainer(param1);
         new EraIcon(param1).add(param2,param3,param4,param5,param6);
      }
      
      public static function setView(param1:Sprite, param2:int, param3:Number, param4:ApplicationDomain = null, param5:Boolean = true, param6:Function = null) : void
      {
         var container:Sprite = param1;
         var era:int = param2;
         var size:Number = param3;
         var domain:ApplicationDomain = param4;
         var needWatiMovie:Boolean = param5;
         var callback:Function = param6;
         DisplayUtil.clearContainer(container);
         new EraIcon(container).setView(era,domain,needWatiMovie,function(param1:Sprite):void
         {
            DisplayUtil.adaptViewSize(param1,size);
            callback && callback(param1);
         });
      }
   }
}

