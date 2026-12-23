// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   import flash.display.Sprite;
   import mmo.interfaces.IDispose;
   
   public class RealViewProxy implements IDispose
   {
      
      protected var layoutInfo:MaterialLayoutInfo;
      
      private var _angle:int = 0;
      
      private var _isEditing:Boolean = false;
      
      protected var viewContainer:Sprite;
      
      public function RealViewProxy(param1:MaterialLayoutInfo)
      {
         super();
         this.layoutInfo = param1;
         this.createViewContainer();
      }
      
      protected function createViewContainer() : void
      {
         this.onCreateViewContianer(new Sprite());
      }
      
      protected function onCreateViewContianer(param1:Sprite) : void
      {
         this.viewContainer = param1;
         if(this.viewContainer is IExtendableItem)
         {
            IExtendableItem(param1).init(this.layoutInfo);
         }
      }
      
      public function get view() : Sprite
      {
         return this.viewContainer;
      }
      
      public function get angleCount() : int
      {
         throw new Error("not implement");
      }
      
      final public function set angle(param1:int) : void
      {
         this._angle = param1;
         this.showRealView();
      }
      
      final public function get angle() : int
      {
         return this._angle;
      }
      
      public function startEdit() : void
      {
         this.isEditing = true;
         this.showRealView();
      }
      
      public function endEdit() : void
      {
         this.isEditing = false;
         this.showRealView();
      }
      
      public function rotateToLeft() : void
      {
         if(this.angleCount == 1)
         {
            return;
         }
         var _loc1_:int = this._angle - 1;
         if(_loc1_ < 0)
         {
            _loc1_ = this.angleCount - 1;
         }
         this.angle = _loc1_;
      }
      
      public function rotateToRight() : void
      {
         if(this.angleCount == 1)
         {
            return;
         }
         var _loc1_:int = this._angle + 1;
         if(_loc1_ > this.angleCount - 1)
         {
            _loc1_ = 0;
         }
         this.angle = _loc1_;
      }
      
      protected function showRealView() : *
      {
         throw new Error("not implement");
      }
      
      protected function get isEditing() : Boolean
      {
         return this._isEditing;
      }
      
      protected function set isEditing(param1:Boolean) : void
      {
         this._isEditing = param1;
         if(this.viewContainer is IExtendableItem)
         {
            IExtendableItem(this.viewContainer).editState = this._isEditing;
         }
      }
      
      public function dispose() : void
      {
         if(this.viewContainer is IDispose)
         {
            IDispose(this.viewContainer).dispose();
         }
         if(this.viewContainer.parent != null)
         {
            this.viewContainer.parent.removeChild(this.viewContainer);
         }
         this.viewContainer = null;
         this.layoutInfo = null;
      }
   }
}

