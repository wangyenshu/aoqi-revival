// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.tips.ITips;
   
   public class NickNameCardTipsView extends Sprite implements ITips
   {
      
      private var _res:Sprite;
      
      public function NickNameCardTipsView()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         var id:int;
         var size:int;
         var mvl:IMaterialViewLoader;
         var mvc:MaterialViewContainer;
         var materialFactory:IMaterialFactory;
         var materialSerivce:IMaterialService;
         var mt:Material;
         var params:Object = param1;
         var res:Sprite = param2;
         this._res = res;
         this.addChild(this._res);
         id = int(params["id"]);
         if(id <= 0)
         {
            return;
         }
         size = 200;
         DisplayUtil.clearContainer(this._res["container"]);
         mvl = ServiceContainer.getService(IMaterialViewLoader);
         mvc = mvl.getView(MaterialTypes.NICKNAMECARD,id,size,size,function(param1:MaterialViewContainer):void
         {
         });
         this._res["container"].addChild(mvc);
         materialFactory = ServiceContainer.getService(IMaterialFactory);
         materialSerivce = materialFactory.getService(MaterialTypes.NICKNAMECARD);
         mt = materialSerivce.getMaterialById(id);
         ActUtil.setText(this._res["txtName"],mt.name);
      }
   }
}

