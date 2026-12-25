// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.panel
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.ProgressFullSprite;
   import mmo.loader.scheduler.ResScheduler;
   
   public class InteractPanelContainer extends Sprite
   {
      
      public function InteractPanelContainer(param1:String, param2:String, param3:Function)
      {
         var url:String = param1;
         var clsName:String = param2;
         var func:Function = param3;
         super();
         ProgressFullSprite.show();
         ResScheduler.getTempResource(url,function(param1:MovieClip, param2:ApplicationDomain):*
         {
            ProgressFullSprite.close();
            addChild(param1);
            if(func != null)
            {
               func.apply(null,[param1]);
            }
         },clsName);
      }
   }
}

