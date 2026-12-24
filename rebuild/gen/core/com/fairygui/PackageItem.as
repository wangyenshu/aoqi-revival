// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.display.Frame;
   import com.fairygui.text.BitmapFont;
   import flash.display.BitmapData;
   import flash.geom.Rectangle;
   import flash.media.Sound;
   
   public class PackageItem
   {
      
      public var owner:UIPackage;
      
      public var type:int;
      
      public var id:String;
      
      public var name:String;
      
      public var exported:Boolean;
      
      public var width:int;
      
      public var height:int;
      
      public var file:String;
      
      public var lastVisitTime:int;
      
      public var callbacks:Array = [];
      
      public var loading:int;
      
      public var loaded:Boolean;
      
      public var highResolution:Array;
      
      public var branches:Array;
      
      public var scale9Grid:Rectangle;
      
      public var scaleByTile:Boolean;
      
      public var smoothing:Boolean;
      
      public var tileGridIndice:int;
      
      public var image:BitmapData;
      
      public var interval:Number;
      
      public var repeatDelay:Number;
      
      public var swing:Boolean;
      
      public var frames:Vector.<Frame>;
      
      public var componentData:XML;
      
      public var displayList:Vector.<DisplayListItem>;
      
      public var extensionType:Object;
      
      public var sound:Sound;
      
      public var bitmapFont:BitmapFont;
      
      public function PackageItem()
      {
         super();
      }
      
      public function addCallback(param1:Function) : void
      {
         var _loc2_:int = this.callbacks.indexOf(param1);
         if(_loc2_ == -1)
         {
            this.callbacks.push(param1);
         }
      }
      
      public function removeCallback(param1:Function) : Function
      {
         var _loc2_:int = this.callbacks.indexOf(param1);
         if(_loc2_ != -1)
         {
            this.callbacks.splice(_loc2_,1);
            return param1;
         }
         return null;
      }
      
      public function completeLoading() : void
      {
         var _loc2_:Function = null;
         this.loading = 0;
         this.loaded = true;
         var _loc1_:Array = this.callbacks.slice();
         for each(_loc2_ in _loc1_)
         {
            _loc2_(this);
         }
         this.callbacks.length = 0;
      }
      
      public function getBranch() : PackageItem
      {
         var _loc1_:String = null;
         if(Boolean(this.branches) && this.owner._branchIndex != -1)
         {
            _loc1_ = this.branches[this.owner._branchIndex];
            if(Boolean(_loc1_))
            {
               return this.owner.getItemById(_loc1_);
            }
         }
         return this;
      }
      
      public function getHighResolution() : PackageItem
      {
         var _loc1_:String = null;
         if(Boolean(this.highResolution) && GRoot.contentScaleLevel > 0)
         {
            _loc1_ = this.highResolution[GRoot.contentScaleLevel - 1];
            if(Boolean(_loc1_))
            {
               return this.owner.getItemById(_loc1_);
            }
         }
         return this;
      }
      
      public function toString() : String
      {
         return this.name;
      }
   }
}

