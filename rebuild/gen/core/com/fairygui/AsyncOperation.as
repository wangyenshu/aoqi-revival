// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.GTimers;
   import flash.utils.getTimer;
   
   public class AsyncOperation
   {
      
      public var callback:Function;
      
      private var _itemList:Vector.<DisplayListItem>;
      
      private var _objectPool:Vector.<GObject>;
      
      private var _index:int;
      
      public function AsyncOperation()
      {
         super();
         this._itemList = new Vector.<DisplayListItem>();
         this._objectPool = new Vector.<GObject>();
      }
      
      public function createObject(param1:String, param2:String) : void
      {
         var _loc4_:PackageItem = null;
         var _loc3_:UIPackage = UIPackage.getByName(param1);
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.getItemByName(param2);
            if(!_loc4_)
            {
               throw new Error("resource not found: " + param2);
            }
            this.internalCreateObject(_loc4_);
            return;
         }
         throw new Error("package not found: " + param1);
      }
      
      public function createObjectFromURL(param1:String) : void
      {
         var _loc2_:PackageItem = UIPackage.getItemByURL(param1);
         if(Boolean(_loc2_))
         {
            this.internalCreateObject(_loc2_);
            return;
         }
         throw new Error("resource not found: " + param1);
      }
      
      public function cancel() : void
      {
         var _loc1_:GObject = null;
         GTimers.inst.remove(this.run);
         this._itemList.length = 0;
         if(this._objectPool.length > 0)
         {
            for each(_loc1_ in this._objectPool)
            {
               _loc1_.dispose();
            }
            this._objectPool.length = 0;
         }
      }
      
      private function internalCreateObject(param1:PackageItem) : void
      {
         this._itemList.length = 0;
         this._objectPool.length = 0;
         this.collectComponentChildren(param1);
         this._itemList.push(new DisplayListItem(param1,null));
         this._index = 0;
         GTimers.inst.add(1,0,this.run);
      }
      
      private function collectComponentChildren(param1:PackageItem) : void
      {
         var _loc4_:DisplayListItem = null;
         var _loc5_:String = null;
         var _loc6_:XMLList = null;
         var _loc7_:XML = null;
         var _loc8_:String = null;
         var _loc9_:PackageItem = null;
         param1.owner.getComponentData(param1);
         var _loc2_:int = int(param1.displayList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.displayList[_loc3_];
            if(_loc4_.packageItem != null && _loc4_.packageItem.type == PackageItemType.Component)
            {
               this.collectComponentChildren(_loc4_.packageItem);
            }
            else if(_loc4_.type == "list")
            {
               _loc5_ = null;
               _loc4_.listItemCount = 0;
               _loc6_ = _loc4_.desc.item;
               for each(_loc7_ in _loc6_)
               {
                  _loc8_ = _loc7_.@url;
                  if(!_loc8_)
                  {
                     if(_loc5_ == null)
                     {
                        _loc5_ = _loc4_.desc.@defaultItem;
                     }
                     _loc8_ = _loc5_;
                     if(!_loc8_)
                     {
                        continue;
                     }
                  }
                  _loc9_ = UIPackage.getItemByURL(_loc8_);
                  if(Boolean(_loc9_))
                  {
                     if(_loc9_.type == PackageItemType.Component)
                     {
                        this.collectComponentChildren(_loc9_);
                     }
                     this._itemList.push(new DisplayListItem(_loc9_,null));
                     ++_loc4_.listItemCount;
                  }
               }
            }
            this._itemList.push(_loc4_);
            _loc3_++;
         }
      }
      
      private function run() : void
      {
         var _loc1_:GObject = null;
         var _loc2_:DisplayListItem = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = getTimer();
         var _loc6_:int = UIConfig.frameTimeForAsyncUIConstruction;
         var _loc7_:int = int(this._itemList.length);
         while(this._index < _loc7_)
         {
            _loc2_ = this._itemList[this._index];
            if(_loc2_.packageItem != null)
            {
               _loc1_ = UIObjectFactory.newObject(_loc2_.packageItem);
               _loc1_.packageItem = _loc2_.packageItem;
               this._objectPool.push(_loc1_);
               ++UIPackage._constructing;
               if(_loc2_.packageItem.type == PackageItemType.Component)
               {
                  _loc3_ = this._objectPool.length - _loc2_.packageItem.displayList.length - 1;
                  GComponent(_loc1_).constructFromResource2(this._objectPool,_loc3_);
                  this._objectPool.splice(_loc3_,_loc2_.packageItem.displayList.length);
               }
               else
               {
                  _loc1_.constructFromResource();
               }
               --UIPackage._constructing;
            }
            else
            {
               _loc1_ = UIObjectFactory.newObject2(_loc2_.type);
               this._objectPool.push(_loc1_);
               if(_loc2_.type == "list" && _loc2_.listItemCount > 0)
               {
                  _loc3_ = this._objectPool.length - _loc2_.listItemCount - 1;
                  _loc4_ = 0;
                  while(_loc4_ < _loc2_.listItemCount)
                  {
                     GList(_loc1_).itemPool.returnObject(this._objectPool[_loc4_ + _loc3_]);
                     _loc4_++;
                  }
                  this._objectPool.splice(_loc3_,_loc2_.listItemCount);
               }
            }
            ++this._index;
            if(this._index % 5 == 0 && getTimer() - _loc5_ >= _loc6_)
            {
               return;
            }
         }
         GTimers.inst.remove(this.run);
         var _loc8_:GObject = this._objectPool[0];
         this._itemList.length = 0;
         this._objectPool.length = 0;
         if(this.callback != null)
         {
            this.callback(_loc8_);
         }
      }
   }
}

