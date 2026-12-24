// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage.module
{
   import mmo.interfaces.barrage.BarrageContainerVirtual;
   import mmo.interfaces.barrage.IBarrageService;
   import mmo.npcservice.barrage.TaskBarrageConfig;
   
   public class BarrageModuleFactory
   {
      
      private var _service:IBarrageService;
      
      public function BarrageModuleFactory(param1:IBarrageService)
      {
         super();
         this._service = param1;
      }
      
      public function getBarrageModule(param1:String, param2:BarrageContainerVirtual = null) : TaskBarrageModule
      {
         return new TaskBarrageModule(this._service,TaskBarrageConfig.getInitParams(param1),param2);
      }
   }
}

