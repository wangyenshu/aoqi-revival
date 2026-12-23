// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.wrapper
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Point;
   import mmo.common.utils.dt.EnumSupport;
   import mmo.interfaces.IDispose;
   import mmo.play.globalfunctions.isTypeOf;
   
   public class DOWrapperElement implements IDispose
   {
      
      private static const ENUM_SUPPORT:EnumSupport = new EnumSupport();
      
      private var _ref:*;
      
      private var _wrapper:DOWrapper;
      
      public function DOWrapperElement()
      {
         super();
         ENUM_SUPPORT.check();
      }
      
      internal static function newInstance(param1:*, param2:DOWrapper) : DOWrapperElement
      {
         ENUM_SUPPORT.lock = false;
         var _loc3_:DOWrapperElement = new DOWrapperElement();
         _loc3_._ref = param1;
         _loc3_._wrapper = param2;
         ENUM_SUPPORT.lock = true;
         return _loc3_;
      }
      
      public function get x() : Number
      {
         return this._ref.x;
      }
      
      public function set x(param1:Number) : void
      {
         this._ref.x = param1;
      }
      
      public function get y() : Number
      {
         return this._ref.y;
      }
      
      public function set y(param1:Number) : void
      {
         this._ref.y = param1;
      }
      
      public function get width() : Number
      {
         return this._ref.width;
      }
      
      public function set width(param1:Number) : void
      {
         this._ref.width = param1;
      }
      
      public function get height() : Number
      {
         return this._ref.height;
      }
      
      public function set height(param1:Number) : void
      {
         this._ref.height = param1;
      }
      
      public function get scaleX() : Number
      {
         return this._ref.scaleX;
      }
      
      public function set scaleX(param1:Number) : void
      {
         this._ref.scaleX = param1;
      }
      
      public function get scaleY() : Number
      {
         return this._ref.scaleY;
      }
      
      public function set scaleY(param1:Number) : void
      {
         this._ref.scaleY = param1;
      }
      
      public function get name() : String
      {
         return this._ref.name;
      }
      
      public function set name(param1:String) : void
      {
         this._ref.name = param1;
      }
      
      public function get visible() : Boolean
      {
         return this._ref.visible;
      }
      
      public function set visible(param1:Boolean) : void
      {
         this._ref.visible = param1;
      }
      
      public function get parent() : *
      {
         return this._ref.parent;
      }
      
      public function get numChildren() : int
      {
         return this._ref.numChildren;
      }
      
      public function addChild(param1:*) : void
      {
         this._ref.addChild(param1);
      }
      
      public function removeChild(param1:*) : void
      {
         this._ref.removeChild(param1);
      }
      
      public function getChildByName(param1:String) : *
      {
         if(isTypeOf(this._ref,GComponent))
         {
            return (this._ref as GComponent).getChild(param1);
         }
         if(isTypeOf(this._ref,DisplayObjectContainer))
         {
            return (this._ref as DisplayObjectContainer).getChildByName(param1);
         }
         throw new Error("Not support ref type.");
      }
      
      public function globalToLocal(param1:Number, param2:Number) : Point
      {
         if(isTypeOf(this._ref,GObject))
         {
            return (this._ref as GObject).globalToLocal(param1,param2);
         }
         if(isTypeOf(this._ref,DisplayObject))
         {
            return (this._ref as DisplayObject).globalToLocal(new Point(param1,param2));
         }
         throw new Error("Not support ref type.");
      }
      
      public function localToGlobal(param1:Number, param2:Number) : Point
      {
         if(isTypeOf(this._ref,GObject))
         {
            return (this._ref as GObject).localToGlobal(param1,param2);
         }
         if(isTypeOf(this._ref,DisplayObject))
         {
            return (this._ref as DisplayObject).localToGlobal(new Point(param1,param2));
         }
         throw new Error("Not support ref type.");
      }
      
      public function get ref() : *
      {
         return this._ref;
      }
      
      public function set ref(param1:*) : void
      {
         this._ref = param1;
      }
      
      public function getChild(param1:*) : *
      {
         if(isTypeOf(param1,String))
         {
            param1 = [this._ref,param1];
         }
         else
         {
            param1 = param1.concat();
            param1.unshift(this._ref);
         }
         return this._wrapper.getPack(this._ref).getChild(param1);
      }
      
      public function getChildW(param1:*, param2:DOWrapperElement = null) : DOWrapperElement
      {
         var _loc3_:* = this.getChild(param1);
         if(param2 != null)
         {
            return param2.bind(_loc3_);
         }
         return this._wrapper.wrap(_loc3_);
      }
      
      public function moveRefToParent() : DOWrapperElement
      {
         this._ref = this.parent;
         return this;
      }
      
      public function attachToParent(param1:DOWrapperElement) : DOWrapperElement
      {
         if(param1 == null)
         {
            this.parent.removeChild(this._ref);
         }
         else
         {
            param1.addChild(this._ref);
         }
         return this;
      }
      
      public function bind(param1:*) : DOWrapperElement
      {
         this._ref = param1;
         return this;
      }
      
      public function isRefNull() : Boolean
      {
         return this._ref === null || this._ref === undefined;
      }
      
      public function dispose() : void
      {
         this._wrapper.remove(this);
      }
      
      public function disposeGObject() : void
      {
         if(isTypeOf(this._ref,GComponent))
         {
            (this._ref as GObject).dispose();
         }
      }
   }
}

