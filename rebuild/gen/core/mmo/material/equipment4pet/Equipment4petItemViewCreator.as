// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.equipment4pet
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.config.ConfigReader;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.material.ViewCreatorBase;
   
   public class Equipment4petItemViewCreator extends ViewCreatorBase
   {
      
      public function Equipment4petItemViewCreator()
      {
         super(MaterialTypes.EQUIPMENT4PET_ITEM);
      }
      
      override public function getView(param1:int, param2:Function = null, param3:* = null, param4:int = 0, param5:int = 0, param6:Boolean = true, param7:ApplicationDomain = null, param8:MovieClip = null) : MaterialViewContainer
      {
         if(param1 == 0)
         {
            if(param6)
            {
               param6 = false;
            }
            if(ConfigReader.instance.debug)
            {
               throw new Error("Invalid equipment id: " + param1);
            }
            HttpCollectClientLogService.collectErrorLog(new Error().getStackTrace());
         }
         return super.getView(param1,param2,param3,param4,param5,param6,param7,param8);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         if(param1 == 0)
         {
            if(ConfigReader.instance.debug)
            {
               throw new Error("Invalid equipment id: " + param1);
            }
            HttpCollectClientLogService.collectErrorLog(new Error().getStackTrace());
            return new Sprite();
         }
         return super.getView2D(param1,param2,param3,param4);
      }
   }
}

