// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.InstanceUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.guardstone.GuardStone;
   import mmo.interfaces.material.guardstone.IGuardStoneService;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class ViewCreatorBase
   {
      
      protected var materialType:int;
      
      public var viewPrefix:String;
      
      public var viewUrl:String;
      
      public var autoMoveWaitMc:Boolean = true;
      
      private var id:int;
      
      private var callback:Function;
      
      private var thisObj:Object;
      
      private var resDomain:ApplicationDomain;
      
      public function ViewCreatorBase(param1:int)
      {
         super();
         this.materialType = param1;
      }
      
      public function getView(param1:int, param2:Function = null, param3:* = null, param4:int = 0, param5:int = 0, param6:Boolean = true, param7:ApplicationDomain = null, param8:MovieClip = null) : MaterialViewContainer
      {
         if(param7 == null)
         {
            param7 = MaterialViewCacher.instance.getCache(this.materialType);
         }
         return new MaterialViewContainer(param1,this.getClassName(param1),this.getFileName(param1),param2,param3,param4,param5,param6,param7,this.autoMoveWaitMc,param8);
      }
      
      public function setView(param1:Sprite, param2:int, param3:Function = null, param4:* = null, param5:ApplicationDomain = null, param6:MovieClip = null) : void
      {
         var container:Sprite = param1;
         var id:int = param2;
         var callback:Function = param3;
         var thisObject:* = param4;
         var domain:ApplicationDomain = param5;
         var extRes:MovieClip = param6;
         this.getView(id,function(param1:MaterialViewContainer):void
         {
            container.addChild(param1);
            if(callback != null)
            {
               callback.apply(thisObject,[param1]);
            }
         },thisObject,0,0,true,domain,extRes);
      }
      
      public function getClassName(param1:int) : String
      {
         return this.viewPrefix + param1;
      }
      
      public function getFileName(param1:int) : String
      {
         return this.viewUrl + param1;
      }
      
      public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         this.id = param1;
         this.callback = param2;
         this.thisObj = param3;
         this.resDomain = param4;
         if(this.resDomain == null)
         {
            this.resDomain = MaterialViewCacher.instance.getCache(this.materialType);
         }
         var _loc5_:* = this.getClassName(param1);
         var _loc6_:String = this.getFileName(param1);
         var _loc7_:DisplayObject = InstanceUtil.getInstance(_loc5_,this.resDomain);
         if(_loc7_ != null)
         {
            this.onGetViewRes(_loc7_);
            return _loc7_;
         }
         ResScheduler.getResource(_loc6_,this.onGetViewRes,_loc5_,this.onIOError,null,ResPriority.NORMAL,false,this.resDomain);
         return null;
      }
      
      private function onGetViewRes(param1:DisplayObject) : void
      {
         var _loc2_:IGuardStoneService = null;
         var _loc3_:GuardStone = null;
         if(this.materialType == MaterialTypes.GUARD_STONE)
         {
            _loc2_ = ServiceContainer.getService(IGuardStoneService);
            _loc3_ = _loc2_.getGuardStoneById(this.id);
            MovieClip(param1["mcQualityLevel"]).gotoAndStop(_loc3_.qualityLevel);
            MovieClip(param1["mcAddProperty"]).gotoAndStop(_loc3_.addPropertyType);
            MovieClip(param1["mcReduceProperty"]).gotoAndStop(_loc3_.redeucePropertyType);
         }
         if(this.callback != null)
         {
            this.callback.apply(this.thisObj,[this.id,param1,this.resDomain]);
         }
         this.callback = null;
         this.thisObj = null;
         this.resDomain = null;
      }
      
      private function onIOError(param1:*) : void
      {
         var _loc2_:DisplayObject = InstanceUtil.getInstance(this.getDefaultClassName(),this.resDomain);
         if(_loc2_ != null)
         {
            this.onGetViewRes(_loc2_);
         }
         ResScheduler.getResource(this.getDefaultFileName(),this.onGetViewRes,this.getDefaultClassName(),null,null,ResPriority.NORMAL,false,this.resDomain);
      }
      
      protected function getDefaultClassName() : String
      {
         return this.getClassName(0);
      }
      
      protected function getDefaultFileName() : String
      {
         return this.getFileName(0);
      }
   }
}

