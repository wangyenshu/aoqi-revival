// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.specialcommondata
{
   import flash.display.Sprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.legend.ILegendService;
   import mmo.interfaces.material.MaterialCommonData;
   
   public class LegendStoneCommonData extends MaterialCommonData
   {
      
      private static var _legendSvc:ILegendService = null;
      
      private var _level:int;
      
      public function LegendStoneCommonData(param1:*, param2:int = -1, param3:int = -1, param4:int = -1)
      {
         var type:* = param1;
         var id:int = param2;
         var level:int = param3;
         var num:int = param4;
         var fixT:Function = function(param1:*):*
         {
            var _loc2_:Array = null;
            if(param1 is String)
            {
               _loc2_ = param1.split(":");
               _loc2_.splice(2,1);
               return _loc2_.join(":");
            }
            return param1;
         };
         super(fixT(type),id,num);
         this._level = type is String ? int((type as String).split(":")[2]) : level;
         if(this._level > 0)
         {
            this.setReserve1(this._level);
         }
         else
         {
            this.setReserve1(1);
         }
      }
      
      public function getIcon() : Sprite
      {
         if(_legendSvc == null)
         {
            _legendSvc = ServiceContainer.getService(ILegendService);
         }
         return _legendSvc.getStoneIcon(_legendSvc.getItemDefine(this.id).levelDefine(this._level));
      }
      
      public function getTips() : Sprite
      {
         if(_legendSvc == null)
         {
            _legendSvc = ServiceContainer.getService(ILegendService);
         }
         return _legendSvc.getItemTips(_legendSvc.getItemDefine(this.id).levelDefine(this._level));
      }
   }
}

