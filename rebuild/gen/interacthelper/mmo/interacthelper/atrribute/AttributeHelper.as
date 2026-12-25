// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.atrribute
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   
   public class AttributeHelper
   {
      
      public function AttributeHelper()
      {
         super();
      }
      
      public static function add(param1:Sprite, param2:int, param3:Number, param4:Number, param5:ApplicationDomain = null, param6:Boolean = true, param7:Boolean = false) : void
      {
         DisplayUtil.clearContainer(param1);
         new AttributeIcon(param1,param2).add(param3,param4,param5,param6,param7);
      }
      
      public static function setView(param1:Sprite, param2:int, param3:Number, param4:ApplicationDomain = null, param5:Boolean = true, param6:Boolean = false, param7:Function = null) : void
      {
         var container:Sprite = param1;
         var attribute:int = param2;
         var size:Number = param3;
         var domain:ApplicationDomain = param4;
         var needWatiMovie:Boolean = param5;
         var isSimple:Boolean = param6;
         var callback:Function = param7;
         DisplayUtil.clearContainer(container);
         new AttributeIcon(container,attribute).setView(domain,needWatiMovie,isSimple,function(param1:Sprite):void
         {
            DisplayUtil.adaptViewSize(param1,size);
            callback && callback(param1);
         });
      }
   }
}

