// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GComponent;
   import com.fairygui.GList;
   import com.fairygui.GObject;
   import com.fairygui.event.ItemEvent;
   import mmo.common.CommonUtil;
   
   public class ListEmulator extends SpriteEmulator
   {
      
      public var renderHandler:Function;
      
      public var selectHandler:Function;
      
      public var mouseHandler:Function;
      
      protected var _array:Array;
      
      public function ListEmulator(param1:GList, param2:Boolean = true)
      {
         super(param1);
         param2 && this.setVirtual();
      }
      
      public function setVirtual() : *
      {
         this.source.asList.setVirtual();
      }
      
      override public function set source(param1:*) : void
      {
         var _loc2_:GList = null;
         if(Boolean(param1))
         {
            super.source = param1;
            _loc2_ = this.source as GList;
            _loc2_.itemRenderer = this.itemRenderer;
            _loc2_.addEventListener(ItemEvent.CLICK,this.onClickItem,false,0,true);
         }
      }
      
      public function get length() : int
      {
         return Boolean(this._array) ? int(this._array.length) : 0;
      }
      
      public function get array() : Array
      {
         return this._array;
      }
      
      public function set array(param1:Array) : *
      {
         this._array = param1 || [];
         this.source.asList.numItems = this._array.length;
      }
      
      public function get selectedIndex() : int
      {
         return this.source.asList.selectedIndex;
      }
      
      public function set selectedIndex(param1:int) : *
      {
         this.source.asList.selectedIndex = param1;
         CommonUtil.applyCallback(this.selectHandler,[param1]);
      }
      
      public function addSelection(param1:int, param2:Boolean = false) : void
      {
         this.source.asList.addSelection(param1,param2);
      }
      
      public function removeSelection(param1:int) : void
      {
         this.source.asList.removeSelection(param1);
      }
      
      public function selectAll() : void
      {
         this.source.asList.selectAll();
      }
      
      public function selectNone() : void
      {
         this.source.asList.selectNone();
      }
      
      public function getCell(param1:int) : GObject
      {
         param1 = int(this.source.asList.itemIndexToChildIndex(param1));
         if(param1 >= 0 && param1 < this.source.asList.numChildren)
         {
            return this.source.asList.getChildAt(param1);
         }
         return null;
      }
      
      public function getItem(param1:int) : *
      {
         if(param1 > -1 && param1 < this._array.length)
         {
            return this._array[param1];
         }
         return null;
      }
      
      public function scrollTo(param1:int) : void
      {
         this.source.asList.scrollToView(param1,false,true);
      }
      
      public function tweenTo(param1:int) : void
      {
         this.source.asList.scrollToView(param1,true,true);
      }
      
      protected function itemRenderer(param1:int, param2:GComponent) : void
      {
         CommonUtil.applyCallback(this.renderHandler,[param2,param1]);
      }
      
      protected function onClickItem(param1:ItemEvent) : void
      {
         var _loc2_:* = this.source.asList.getChildIndex(param1.itemObject);
         _loc2_ = this.source.asList.childIndexToItemIndex(_loc2_);
         if(this.mouseHandler != null)
         {
            CommonUtil.applyCallback(this.mouseHandler,[param1,_loc2_]);
         }
         if(param1.type === ItemEvent.CLICK)
         {
            CommonUtil.applyCallback(this.selectHandler,[_loc2_]);
         }
      }
   }
}

