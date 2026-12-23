// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.utils.getQualifiedClassName;
   
   public class DisplayObjectEmulator extends Emulator
   {
      
      public function DisplayObjectEmulator(param1:*)
      {
         super();
         if(param1 is DisplayObject || param1 is GObject)
         {
            this.source = param1;
            return;
         }
         throw new Error("nonsupport type " + getQualifiedClassName(param1) + " only support DisplayObject and GObject");
      }
      
      public function get x() : Number
      {
         return this._source.x;
      }
      
      public function set x(param1:Number) : void
      {
         this._source.x = param1;
      }
      
      public function get y() : Number
      {
         return this._source.y;
      }
      
      public function set y(param1:Number) : void
      {
         this._source.y = param1;
      }
      
      public function get width() : Number
      {
         return this._source.width;
      }
      
      public function set width(param1:Number) : void
      {
         this._source.width = param1;
      }
      
      public function get height() : Number
      {
         return this._source.height;
      }
      
      public function set height(param1:Number) : void
      {
         this._source.height = param1;
      }
      
      public function get scaleX() : Number
      {
         return this._source.scaleX;
      }
      
      public function set scaleX(param1:Number) : void
      {
         this._source.scaleX = param1;
      }
      
      public function get scaleY() : Number
      {
         return this._source.scaleY;
      }
      
      public function set scaleY(param1:Number) : *
      {
         this._source.scaleY = param1;
      }
      
      public function get alpha() : Number
      {
         return this._source.alpha;
      }
      
      public function set alpha(param1:Number) : *
      {
         this._source.alpha = param1;
      }
      
      public function get visible() : Boolean
      {
         return this._source.visible;
      }
      
      public function set visible(param1:Boolean) : *
      {
         this._source.visible = param1;
      }
      
      public function get rotation() : Number
      {
         return this._source.rotation;
      }
      
      public function set rotation(param1:Number) : void
      {
         this._source.rotation = param1;
      }
      
      public function get name() : String
      {
         return this._source.name;
      }
      
      public function set name(param1:String) : void
      {
         this._source.name = param1;
      }
      
      public function get parent() : *
      {
         return this._source.parent;
      }
      
      public function set parent(param1:*) : void
      {
         this._source.parent = param1;
      }
      
      public function get stage() : *
      {
         if(this.isGObject)
         {
            return this.asGObject.displayObject.stage;
         }
         return this._source.stage;
      }
      
      public function get asDisPlayObject() : DisplayObject
      {
         return this._source as DisplayObject;
      }
   }
}

