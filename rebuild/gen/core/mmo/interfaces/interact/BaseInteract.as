// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interact
{
   import flash.display.Sprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialGetPanel;
   import mmo.interfaces.task.ITaskHelper;
   
   public class BaseInteract extends Sprite implements ICacheableInteract
   {
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      public function BaseInteract()
      {
         super();
      }
      
      public function init() : void
      {
      }
      
      public function initFromAO(param1:Object) : void
      {
      }
      
      public function toAO() : Object
      {
         return null;
      }
      
      public function initFromAoWithParams(param1:Object, param2:String) : void
      {
      }
      
      public function dispose() : void
      {
      }
      
      public function get isTired() : Boolean
      {
         var _loc1_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         return _loc1_.isOverHalfTime();
      }
      
      public function get isVeryTired() : Boolean
      {
         var _loc1_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         return _loc1_.getAvailableTime() <= 0;
      }
      
      public function showBonus(param1:int, param2:Function = null) : void
      {
         var _loc3_:IMaterialGetPanel = ServiceContainer.getService(IMaterialGetPanel);
         _loc3_.showPanelWithChangeSet(param1,param2);
      }
      
      public function getNewChangeSetId() : int
      {
         var _loc1_:IAmountUpdateService = ServiceContainer.getService(IAmountUpdateService);
         return _loc1_.getServerMaterialKey();
      }
      
      public function get interactHelper() : IInteractHelper
      {
         return this._interactHelper;
      }
      
      public function loadPlayMovie(param1:String, param2:String, param3:Function) : void
      {
         var _loc4_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
         _loc4_.load_PlayMovie(param1,param2,param3);
      }
      
      final protected function onInited() : void
      {
         this.dispatchEvent(new InteractEvent(InteractEvent.INITED));
         this.onSceneInited();
      }
      
      protected function onSceneInited() : void
      {
      }
   }
}

