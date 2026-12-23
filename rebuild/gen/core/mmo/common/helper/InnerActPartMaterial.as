// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.task.ITaskHelper;
   
   public class InnerActPartMaterial
   {
      
      public function InnerActPartMaterial()
      {
         super();
      }
      
      private static function lockScreen(param1:Boolean, param2:Number = 0, param3:Boolean = false) : void
      {
         var _loc4_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
         _loc4_.lockScreen(param1,param2,param3);
      }
      
      private static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public static function getMaterialIconView(param1:int, param2:int, param3:Number = 0, param4:Boolean = true) : Sprite
      {
         var _loc7_:IMaterialFactory = null;
         var _loc8_:IMaterialService = null;
         var _loc9_:Material = null;
         var _loc5_:IMaterialViewLoader = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
         var _loc6_:MaterialViewContainer = _loc5_.getView(param1,param2,param3,param3);
         if(param4)
         {
            _loc7_ = ServiceContainer.getService(IMaterialFactory);
            _loc8_ = _loc7_.getService(param1);
            _loc9_ = _loc8_.getMaterialById(param2);
            if(_loc9_ != null)
            {
               if(param1 == MaterialTypes.CLOTHES)
               {
                  TipsManager.getInstance().addClothesTips(_loc6_,param2 + "");
               }
               else
               {
                  TipsManager.getInstance().addComplexTips(_loc6_,_loc9_.name,_loc9_.description);
               }
            }
         }
         return _loc6_;
      }
      
      public static function loadMaterialView(param1:int, param2:int, param3:Sprite, param4:Number, param5:Boolean = false) : void
      {
         var mvl:IMaterialViewLoader;
         var mvc:MaterialViewContainer;
         var materialFactory:IMaterialFactory;
         var materialSerivce:IMaterialService;
         var mt:Material;
         var type:int = param1;
         var id:int = param2;
         var container:Sprite = param3;
         var width:Number = param4;
         var showClothTips:Boolean = param5;
         if(container == null)
         {
            return;
         }
         DisplayUtil.clearContainer(container);
         mvl = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
         mvc = mvl.getView(type,id,width,width,function(param1:MaterialViewContainer):void
         {
            if(Boolean(container))
            {
               container.addChild(param1);
               DisplayUtil.middleDisplay(param1,width,width);
            }
         });
         materialFactory = ServiceContainer.getService(IMaterialFactory);
         materialSerivce = materialFactory.getService(type);
         mt = materialSerivce.getMaterialById(id);
         if(showClothTips && type == MaterialTypes.CLOTHES)
         {
            TipsManager.getInstance().addClothesTips(mvc,id + "");
         }
         else
         {
            TipsManager.getInstance().addComplexTips(mvc,mt.name,mt.description);
         }
      }
      
      public static function loadMaterialIcon(param1:int, param2:int, param3:Sprite, param4:Number, param5:Boolean = false) : void
      {
         var mvl:IMaterialViewLoader;
         var type:int = param1;
         var id:int = param2;
         var container:Sprite = param3;
         var size:Number = param4;
         var showClothTips:Boolean = param5;
         if(container == null)
         {
            return;
         }
         DisplayUtil.clearContainer(container);
         mvl = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
         mvl.getView(type,id,0,0,function(param1:MaterialViewContainer):void
         {
            container.addChild(param1);
            var _loc2_:Rectangle = param1.getBounds(container);
            var _loc3_:Rectangle = DisplayUtil.getVisibleBounds(param1);
            param1.scaleX = param1.scaleY = Math.min(size / _loc3_.width,size / _loc3_.height);
            param1.x = size / 2 - (_loc3_.width / 2 + _loc2_.x + _loc3_.x) * param1.scaleX;
            param1.y = size / 2 - (_loc3_.height / 2 + _loc2_.y + _loc3_.y) * param1.scaleY;
            var _loc4_:IMaterialFactory = ServiceContainer.getService(IMaterialFactory);
            var _loc5_:IMaterialService = _loc4_.getService(type);
            var _loc6_:Material = _loc5_.getMaterialById(id);
            if(showClothTips && type == MaterialTypes.CLOTHES)
            {
               TipsManager.getInstance().addClothesTips(param1,id + "");
            }
            else
            {
               TipsManager.getInstance().addComplexTips(param1,_loc6_.name,_loc6_.description);
            }
         });
      }
   }
}

