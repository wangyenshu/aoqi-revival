// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.petsign
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.MovieClip;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.loader.scheduler.ResScheduler;
   
   public class PetSignHelper
   {
      
      public function PetSignHelper()
      {
         super();
      }
      
      public static function setPetSign(param1:int, param2:*, param3:Number = 0, param4:Number = 0, param5:Number = 1) : void
      {
         var data:PetDictionaryDataItem = null;
         var raceId:int = param1;
         var res:* = param2;
         var x:Number = param3;
         var y:Number = param4;
         var scale:Number = param5;
         var dictionary:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         data = dictionary.getDataItemByRaceId(raceId);
         ResScheduler.getResource("interact/petsign_res",function(param1:MovieClip):*
         {
            param1.x = x;
            param1.y = y;
            DisplayUtil.clearContainer(res);
            var _loc2_:int = 1;
            res.visible = true;
            if(data.isLingChu())
            {
               _loc2_ = 9;
            }
            else if(data.isShenYun())
            {
               _loc2_ = 8;
            }
            else if(data.isXingJi())
            {
               _loc2_ = 7;
            }
            else if(data.isQiYuan())
            {
               _loc2_ = 6;
            }
            else if(data.isTianQi())
            {
               _loc2_ = 5;
            }
            else if(data.isLegend())
            {
               _loc2_ = 4;
            }
            else if(data.isGodJob())
            {
               _loc2_ = 3;
            }
            param1.gotoAndStop(_loc2_);
            param1.scaleX = param1.scaleY = scale;
            if(res is GComponent)
            {
               res.addChild(new GObject(param1));
            }
            else
            {
               res.addChild(param1);
            }
         },"mmo.interacthelper.PetSign_Res");
      }
   }
}

