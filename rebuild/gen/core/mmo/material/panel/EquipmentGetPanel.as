// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.equipment4pet.EInfo;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetEquipmentStrategy;
   
   public class EquipmentGetPanel extends MaterialPanelBase
   {
      
      public function EquipmentGetPanel()
      {
         super(new GetEquipmentStrategy(),new DefaultShowStrategy());
      }
      
      override protected function initPanel() : void
      {
         var pos:String = null;
         var txtContent:TextField = null;
         pos = "源兽仓库中";
         var mc:MovieClip = MovieClip(content.getChildByName("ct"));
         while(mc.numChildren > 0)
         {
            mc.removeChildAt(0);
         }
         mc.addChild(this.data.view);
         DisplayUtil.scaleDisplay(this.data.view,40,40,true);
         this.data.view.x = 22.8;
         this.data.view.y = 26.7;
         txtContent = content.getChildByName("txt") as TextField;
         txtContent.text = "";
         ServiceContainer.tryGetService(IEquipment4PetService,function(param1:IEquipment4PetService, param2:Object):void
         {
            var _loc5_:String = null;
            var _loc3_:EInfo = param1.getEquipmentInfoByDefineId(data.mid);
            var _loc4_:int = data.num;
            _loc5_ = _loc4_.toString() + "星";
            txtContent.text = "【" + _loc5_ + "】" + data.mName + " 已经放入你的" + pos;
         });
      }
   }
}

