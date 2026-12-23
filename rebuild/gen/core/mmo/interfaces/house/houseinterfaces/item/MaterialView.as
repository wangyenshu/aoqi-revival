// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.house.houseinterfaces.IHouse;
   import mmo.interfaces.house.houseinterfaces.mountpoint.MountPointInfo;
   import mmo.interfaces.house.houseinterfaces.mountpoint.MountPointTypes;
   import mmo.loader.layer.LayerManager;
   
   public class MaterialView extends Sprite implements IDispose
   {
      
      private var _layoutInfo:MaterialLayoutInfo;
      
      private var _house:IHouse;
      
      protected var realViewProxy:RealViewProxy;
      
      protected var _dragState:int = 0;
      
      protected var _recycleBox:Sprite;
      
      protected var _stopSign:Sprite;
      
      private var _mountPointInfo:MountPointInfo;
      
      private var _isDragInto:Boolean = false;
      
      protected var isDisposed:Boolean = false;
      
      public function MaterialView(param1:MaterialLayoutInfo)
      {
         super();
         this._layoutInfo = param1;
      }
      
      public function get layoutInfo() : MaterialLayoutInfo
      {
         return this._layoutInfo;
      }
      
      public function get house() : IHouse
      {
         return this._house;
      }
      
      public function get dragState() : int
      {
         return this._dragState;
      }
      
      public function get isDragInto() : Boolean
      {
         return this._isDragInto;
      }
      
      final public function show(param1:IHouse) : void
      {
         this._house = param1;
         this.createRealView();
      }
      
      protected function createRealView() : void
      {
         this.onCreatedRealView(null);
      }
      
      protected function onCreatedRealView(param1:RealViewProxy) : void
      {
         if(this.isDisposed)
         {
            return;
         }
         this.realViewProxy = param1;
         this.realViewProxy.angle = this._layoutInfo.angle;
         this.addChild(this.realViewProxy.view);
         var _loc2_:Point = this.getPosition();
         this.x = _loc2_.x;
         this.y = _loc2_.y;
         this._house.container.addChild(this);
         this.recordPosition();
      }
      
      protected function getPosition() : Point
      {
         var _loc1_:Point = null;
         if(this._layoutInfo.x == int.MAX_VALUE)
         {
            _loc1_ = this._house.getItemInitPoint(this.layoutInfo.source.itemType);
            if(_loc1_ != null)
            {
               return _loc1_;
            }
            return new Point(this._house.defaultInitPoint.x,this._house.defaultInitPoint.y);
         }
         return new Point(this._layoutInfo.x,this._layoutInfo.y);
      }
      
      public function startEdit(param1:Boolean) : void
      {
         this._isDragInto = param1;
         this.realViewProxy.startEdit();
         this.startDrag();
         this.switchLayer(true);
      }
      
      private function switchLayer(param1:Boolean) : void
      {
         if(param1)
         {
            LayerManager.getBaseControl().addChild(this);
         }
         else
         {
            this.house.container.addChild(this);
         }
      }
      
      public function endEdit() : void
      {
         this.stopDrag();
         if(this.dragState == MaterialViewDragState.OUTSIDE)
         {
            this.remove();
            return;
         }
         if(!this.isPositionValid())
         {
            this.remove();
            return;
         }
         if(this.dragState == MaterialViewDragState.NORMAL)
         {
            this.realViewProxy.endEdit();
            this.switchLayer(false);
            this.recordPosition();
         }
         else if(!this._isDragInto)
         {
            this.realViewProxy.endEdit();
            this.switchLayer(false);
            this.resetPreState();
         }
         else
         {
            this.remove();
         }
      }
      
      public function endEditAndRemove() : void
      {
         this.stopDrag();
         this.remove();
      }
      
      private function remove() : void
      {
         this.layoutInfo.source.creator.unUse(this);
         this.dispose();
      }
      
      private function recordPosition() : void
      {
         this.layoutInfo.x = this.x;
         this.layoutInfo.y = this.y;
         if(this.realViewProxy != null)
         {
            this.layoutInfo.angle = this.realViewProxy.angle;
         }
      }
      
      private function resetPreState() : void
      {
         this.realViewProxy.view.alpha = 1;
         this._dragState = MaterialViewDragState.NORMAL;
         this.x = this.layoutInfo.x;
         this.y = this.layoutInfo.y;
         this.realViewProxy.angle = this.layoutInfo.angle;
         this.removeRecycleBox();
         this.removeStopSign();
      }
      
      public function onHitBerth(param1:MountPointInfo, param2:Boolean = false) : void
      {
         if(param2)
         {
            this.showOutsideState();
            return;
         }
         if(Boolean(this._mountPointInfo) && this._mountPointInfo.type == param1.type)
         {
            return;
         }
         if(this.validateBerth(param1))
         {
            this.showNormalState();
         }
         else
         {
            this.showInvalidState();
         }
         this._mountPointInfo = param1;
      }
      
      protected function validateBerth(param1:MountPointInfo) : Boolean
      {
         if(param1.canMount(this.layoutInfo.source.itemType))
         {
            return true;
         }
         return false;
      }
      
      protected function showNormalState() : void
      {
         this.realViewProxy.view.alpha = 1;
         this._dragState = MaterialViewDragState.NORMAL;
         this.removeRecycleBox();
         this.removeStopSign();
      }
      
      protected function showOutsideState() : void
      {
         this.realViewProxy.view.alpha = 0.5;
         this._dragState = MaterialViewDragState.OUTSIDE;
         this.addRecycleBox();
         this.removeStopSign();
      }
      
      protected function showInvalidState() : void
      {
         this.realViewProxy.view.alpha = 0.5;
         this._dragState = MaterialViewDragState.INVALID;
         this.addStopSign();
         this.removeRecycleBox();
      }
      
      protected function addRecycleBox() : void
      {
         if(this._recycleBox != null)
         {
            return;
         }
         var _loc1_:Class = getDefinitionByName("mmo.housecommon.RecycleBox") as Class;
         this._recycleBox = new _loc1_();
         this.addChild(this._recycleBox);
      }
      
      protected function removeRecycleBox() : void
      {
         if(this._recycleBox != null)
         {
            this.removeChild(this._recycleBox);
         }
         this._recycleBox = null;
      }
      
      public function rotateToLeft() : void
      {
         this.realViewProxy.rotateToLeft();
      }
      
      public function rotateToRight() : void
      {
         this.realViewProxy.rotateToRight();
      }
      
      protected function isPositionValid() : Boolean
      {
         if(!this.validateBerth(this._mountPointInfo))
         {
            return false;
         }
         var _loc1_:Point = this.realViewProxy.view.localToGlobal(new Point(0,0));
         var _loc2_:DisplayObject = this._house.getMountPointByType(MountPointTypes.OUTSIDE).mountPoint;
         return _loc1_.x < 960 && _loc1_.x > 0 && _loc1_.y > 0 && _loc1_.y < 560 && !_loc2_.hitTestPoint(_loc1_.x,_loc1_.y,true);
      }
      
      protected function removeStopSign() : void
      {
         if(this._stopSign != null && this.contains(this._stopSign))
         {
            this.removeChild(this._stopSign);
            this._stopSign = null;
         }
      }
      
      protected function addStopSign() : void
      {
         var _loc1_:Class = null;
         if(this._stopSign == null)
         {
            _loc1_ = getDefinitionByName("mmo.housecommon.StopSign") as Class;
            this._stopSign = new _loc1_();
            this.addChild(this._stopSign);
         }
      }
      
      public function dispose() : void
      {
         if(this.isDisposed)
         {
            return;
         }
         this.isDisposed = true;
         this.removeRecycleBox();
         this.removeStopSign();
         if(this.realViewProxy != null)
         {
            this.realViewProxy.dispose();
            this.realViewProxy = null;
         }
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
         this._house = null;
         this._layoutInfo = null;
      }
   }
}

