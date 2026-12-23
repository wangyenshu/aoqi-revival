// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.tips.ITips;
   
   public class RobotShopClothesTipsView extends Sprite implements ITips
   {
      
      private var _materialFactory:IMaterialFactory = ServiceContainer.getService(IMaterialFactory);
      
      private var _mvl:IMaterialViewLoader = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
      
      private const TotalItem:int = 24;
      
      private var _res:Sprite;
      
      public function RobotShopClothesTipsView()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         this._res = param2;
         this.addChild(this._res);
         var _loc3_:Array = param1["data"];
         if(_loc3_ == null)
         {
            _loc3_ = [];
         }
         this.onChangeUpdateFun(_loc3_);
      }
      
      private function onChangeUpdateFun(param1:Array) : void
      {
         var _loc4_:MovieClip = null;
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < this.TotalItem)
         {
            _loc4_ = this._res["item_" + _loc3_];
            if(_loc4_)
            {
               if(_loc3_ >= _loc2_)
               {
                  _loc4_.visible = false;
               }
               else
               {
                  _loc4_.visible = true;
                  this.initItem(_loc4_,param1[_loc3_]);
               }
            }
            _loc3_++;
         }
      }
      
      private function initItem(param1:MovieClip, param2:int, param3:int = 1, param4:Number = 70) : void
      {
         var mcCon:MovieClip;
         var mvc:MaterialViewContainer;
         var materialSerivce:IMaterialService;
         var mt:Material;
         var mcItem:MovieClip = param1;
         var clothId:int = param2;
         var type:int = param3;
         var width:Number = param4;
         if(!mcItem || clothId <= 0)
         {
            return;
         }
         mcCon = mcItem["mcCon"];
         DisplayUtil.clearContainer(mcCon);
         mvc = this._mvl.getView(type,clothId,width,width,function(param1:MaterialViewContainer):void
         {
            DisplayUtil.middleDisplay(param1,width,width);
         });
         materialSerivce = this._materialFactory.getService(type);
         mt = materialSerivce.getMaterialById(clothId);
         mcCon.addChild(mvc);
         if(mt != null)
         {
            ActUtil.setText(mcItem["txtName"],mt.name);
         }
         else
         {
            ActUtil.setText(mcItem["txtName"],"未知名字");
         }
      }
   }
}

