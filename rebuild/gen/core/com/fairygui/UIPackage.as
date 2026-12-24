// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.display.Frame;
   import com.fairygui.text.BMGlyph;
   import com.fairygui.text.BitmapFont;
   import com.fairygui.utils.GTimers;
   import com.fairygui.utils.PixelHitTestData;
   import com.fairygui.utils.ToolSet;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.LoaderInfo;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.geom.Rectangle;
   import flash.media.Sound;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   
   public class UIPackage
   {
      
      public static var _constructing:int;
      
      private static var _lastId:int = 0;
      
      private static var PreLoad:* = {"aqcommonres/aqcommonres":true};
      
      private static var _instById:Object = {};
      
      private static var _instByName:Object = {};
      
      private static var _bitmapFonts:Object = {};
      
      private static var _srcId2Id:Object = {};
      
      private static var _id2SrcId:Object = {};
      
      private static var _preloadGroup:Object = {};
      
      private static var _loadingQueue:Array = [];
      
      private static var _stringsSource:Object = null;
      
      private static var _branch:String = null;
      
      private static var _vars:Object = {};
      
      private var _id:String;
      
      private var _name:String;
      
      private var _items:Vector.<PackageItem>;
      
      private var _itemsById:Object;
      
      private var _itemsByName:Object;
      
      private var _hitTestDatas:Object;
      
      private var _customId:String;
      
      private var _branches:Array;
      
      internal var _branchIndex:int;
      
      private var _reader:IUIPackageReader;
      
      public function UIPackage()
      {
         super();
         this._items = new Vector.<PackageItem>();
         this._hitTestDatas = {};
         this._branches = [];
         this._branchIndex = -1;
      }
      
      public static function getById(param1:String) : UIPackage
      {
         return _instById[param1];
      }
      
      public static function getId(param1:String) : String
      {
         return _srcId2Id[param1];
      }
      
      public static function getByName(param1:String) : UIPackage
      {
         return _instByName[param1];
      }
      
      public static function getPackage(param1:String) : UIPackage
      {
         return getByName(param1) || getById(param1);
      }
      
      public static function addPackage(param1:String, param2:ByteArray, param3:ByteArray) : UIPackage
      {
         var _loc4_:UIPackage = new UIPackage();
         _loc4_._name = param1;
         var _loc5_:ZipUIPackageReader = new ZipUIPackageReader(param2,param3);
         _loc4_.create(_loc5_);
         _instById[_loc4_.id] = _loc4_;
         _instByName[_loc4_.name] = _loc4_;
         return _loc4_;
      }
      
      public static function removePackage(param1:String) : void
      {
         var _loc2_:UIPackage = getPackage(param1);
         if(!_loc2_)
         {
            throw new Error("unknown package: " + param1);
         }
         _loc2_.dispose();
         delete _instById[_loc2_.id];
         delete _instByName[_loc2_.name];
         var _loc3_:* = _id2SrcId[_loc2_.id];
         delete _srcId2Id[_loc3_];
         delete _id2SrcId[_loc2_.id];
         if(Boolean(_loc2_._customId))
         {
            delete _instById[_loc2_._customId];
         }
      }
      
      public static function createObject(param1:String, param2:String, param3:Object = null, param4:Array = null) : GObject
      {
         var _loc5_:UIPackage = getPackage(param1);
         if(Boolean(_loc5_))
         {
            return _loc5_.createObject(param2,param3,param4);
         }
         return null;
      }
      
      public static function createObjectFromURL(param1:String, param2:Object = null, param3:Array = null) : GObject
      {
         var _loc4_:PackageItem = getItemByURL(param1);
         if(Boolean(_loc4_))
         {
            return _loc4_.owner.internalCreateObject(_loc4_,param2,param3);
         }
         return null;
      }
      
      public static function getItemURL(param1:String, param2:String) : String
      {
         var _loc5_:String = null;
         var _loc3_:UIPackage = getByName(param1);
         if(!_loc3_)
         {
            if(param1.indexOf("/") < 0)
            {
               for(_loc5_ in PreLoad)
               {
                  if(_loc5_.indexOf(param1) >= 0)
                  {
                     param1 = _loc5_;
                  }
               }
            }
            _loc3_ = getByName(param1);
            if(!_loc3_)
            {
               return null;
            }
         }
         var _loc4_:PackageItem = _loc3_._itemsByName[param2];
         if(!_loc4_)
         {
            return null;
         }
         return "ui://" + _loc3_.id + _loc4_.id;
      }
      
      public static function getItemByURL(param1:String, param2:String = "") : PackageItem
      {
         var _loc5_:String = null;
         var _loc6_:UIPackage = null;
         var _loc7_:Array = null;
         var _loc8_:String = null;
         var _loc9_:int = 0;
         var _loc10_:String = null;
         var _loc11_:String = null;
         if(param1 == null)
         {
            return null;
         }
         var _loc3_:int = param1.indexOf("//");
         if(_loc3_ == -1)
         {
            return null;
         }
         var _loc4_:int = param1.indexOf("/",_loc3_ + 2);
         if(_loc4_ == -1)
         {
            if(param1.length > 13)
            {
               _loc5_ = param1.substr(5,8);
               _loc6_ = getById(_loc5_);
               if(!_loc6_ && param2 != "")
               {
                  _loc7_ = param2.split("/");
                  param2 = _loc7_.slice(0,_loc7_.length - 1).join("/");
                  _loc6_ = getById(getId(param2 == "" ? _loc5_ : param2 + "/" + _loc5_));
               }
               if(!_loc6_)
               {
                  param2 = _preloadGroup[_loc5_];
                  if(Boolean(param2))
                  {
                     _loc6_ = getByName(param2);
                  }
               }
               if(_loc6_ != null)
               {
                  _loc8_ = param1.substr(13);
                  return _loc6_.getItemById(_loc8_);
               }
            }
         }
         else
         {
            _loc9_ = param1.lastIndexOf("/");
            _loc10_ = param1.substring(_loc3_ + 2,_loc9_);
            _loc6_ = UIPackage.getByName(_loc10_);
            if(Boolean(_loc6_))
            {
               _loc11_ = param1.substr(_loc9_ + 1);
               return _loc6_.getItemByName(_loc11_);
            }
         }
         return null;
      }
      
      public static function normalizeURL(param1:String) : String
      {
         if(param1 == null)
         {
            return null;
         }
         var _loc2_:int = param1.indexOf("//");
         if(_loc2_ == -1)
         {
            return null;
         }
         var _loc3_:int = param1.indexOf("/",_loc2_ + 2);
         if(_loc3_ == -1)
         {
            return param1;
         }
         var _loc4_:int = param1.lastIndexOf("/");
         var _loc5_:String = param1.substring(_loc2_ + 2,_loc4_);
         var _loc6_:String = param1.substr(_loc4_ + 1);
         return getItemURL(_loc5_,_loc6_);
      }
      
      public static function getBitmapFontByURL(param1:String) : BitmapFont
      {
         return _bitmapFonts[param1];
      }
      
      public static function setStringsSource(param1:XML) : void
      {
         var _loc3_:XML = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:Object = null;
         _stringsSource = {};
         var _loc2_:XMLList = param1.string;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = _loc3_.@name;
            _loc5_ = _loc3_.toString();
            _loc6_ = _loc4_.indexOf("-");
            if(_loc6_ != -1)
            {
               _loc7_ = _loc4_.substr(0,_loc6_);
               _loc8_ = _loc4_.substr(_loc6_ + 1);
               _loc9_ = _stringsSource[_loc7_];
               if(!_loc9_)
               {
                  _loc9_ = {};
                  _stringsSource[_loc7_] = _loc9_;
               }
               _loc9_[_loc8_] = _loc5_;
            }
         }
      }
      
      public static function get branch() : String
      {
         return _branch;
      }
      
      public static function set branch(param1:String) : void
      {
         var _loc2_:String = null;
         var _loc3_:UIPackage = null;
         _branch = param1;
         for(_loc2_ in _instById)
         {
            _loc3_ = _instById[_loc2_];
            if(Boolean(_loc3_._branches))
            {
               _loc3_._branchIndex = _loc3_._branches.indexOf(_branch);
            }
         }
      }
      
      public static function getVar(param1:String) : *
      {
         return _vars[param1];
      }
      
      public static function setVar(param1:String, param2:*) : void
      {
         if(param2 == undefined)
         {
            delete _vars[param1];
         }
         else
         {
            _vars[param1] = param2;
         }
      }
      
      public static function loadingCount() : int
      {
         return _loadingQueue.length;
      }
      
      public static function waitToLoadCompleted(param1:Function) : void
      {
         GTimers.inst.add(10,0,checkComplete,param1);
      }
      
      private static function checkComplete(param1:Function) : void
      {
         if(_loadingQueue.length == 0)
         {
            GTimers.inst.remove(checkComplete);
            param1();
         }
      }
      
      private function create(param1:IUIPackageReader) : void
      {
         var _loc2_:String = null;
         var _loc3_:PackageItem = null;
         var _loc4_:XML = null;
         var _loc5_:Array = null;
         var _loc12_:ByteArray = null;
         var _loc15_:PixelHitTestData = null;
         this._reader = param1;
         var _loc6_:Boolean = Boolean(XML.ignoreWhitespace);
         XML.ignoreWhitespace = true;
         _loc2_ = this._reader.readDescFile("package.xml");
         var _loc7_:XML = new XML(_loc2_);
         XML.ignoreWhitespace = _loc6_;
         var _loc8_:String = this._name.substr(0,this.name.lastIndexOf("/") + 1);
         var _loc9_:String = _loc8_ + _loc7_.@id;
         if(Boolean(PreLoad[this._name]))
         {
            _preloadGroup[_loc7_.@id] = this._name;
         }
         ++_lastId;
         this._id = _lastId + "";
         while(this._id.length < 8)
         {
            this._id = "0" + this._id;
         }
         _srcId2Id[_loc9_] = this._id;
         _id2SrcId[this._id] = _loc9_;
         _loc2_ = _loc7_.@branches;
         if(Boolean(_loc2_))
         {
            this._branches = _loc2_.split(",");
            if(Boolean(_branch))
            {
               this._branchIndex = this._branches.indexOf(_branch);
            }
         }
         var _loc10_:Boolean = this._branches.length > 0;
         this._itemsById = {};
         this._itemsByName = {};
         var _loc11_:XMLList = _loc7_.resources.elements();
         for each(_loc4_ in _loc11_)
         {
            _loc3_ = new PackageItem();
            _loc3_.owner = this;
            _loc3_.type = PackageItemType.parseType(_loc4_.name().localName);
            _loc3_.id = _loc4_.@id;
            _loc3_.name = _loc4_.@name;
            _loc3_.file = _loc4_.@file;
            _loc2_ = _loc4_.@exported;
            _loc3_.exported = _loc2_ == "true";
            _loc2_ = _loc4_.@size;
            _loc5_ = _loc2_.split(",");
            _loc3_.width = int(_loc5_[0]);
            _loc3_.height = int(_loc5_[1]);
            _loc2_ = _loc4_.@branch;
            if(Boolean(_loc2_))
            {
               _loc3_.name = _loc2_ + "/" + _loc3_.name;
            }
            _loc2_ = _loc4_.@branches;
            if(Boolean(_loc2_))
            {
               if(_loc10_)
               {
                  _loc3_.branches = _loc2_.split(",");
               }
               else
               {
                  this._itemsById[_loc2_] = _loc3_;
               }
            }
            switch(_loc3_.type)
            {
               case PackageItemType.Image:
                  _loc2_ = _loc4_.@scale;
                  if(_loc2_ == "9grid")
                  {
                     _loc3_.scale9Grid = new Rectangle();
                     _loc2_ = _loc4_.@scale9grid;
                     _loc5_ = _loc2_.split(",");
                     _loc3_.scale9Grid.x = _loc5_[0];
                     _loc3_.scale9Grid.y = _loc5_[1];
                     _loc3_.scale9Grid.width = _loc5_[2];
                     _loc3_.scale9Grid.height = _loc5_[3];
                     _loc2_ = _loc4_.@gridTile;
                     if(Boolean(_loc2_))
                     {
                        _loc3_.tileGridIndice = parseInt(_loc2_);
                     }
                  }
                  else if(_loc2_ == "tile")
                  {
                     _loc3_.scaleByTile = true;
                  }
                  _loc2_ = _loc4_.@smoothing;
                  _loc3_.smoothing = _loc2_ != "false";
                  _loc2_ = _loc4_.@highRes;
                  if(Boolean(_loc2_))
                  {
                     _loc3_.highResolution = _loc2_.split(",");
                  }
                  break;
               case PackageItemType.MovieClip:
                  _loc2_ = _loc4_.@smoothing;
                  _loc3_.smoothing = _loc2_ != "false";
                  _loc2_ = _loc4_.@highRes;
                  if(Boolean(_loc2_))
                  {
                     _loc3_.highResolution = _loc2_.split(",");
                  }
                  break;
               case PackageItemType.Component:
                  UIObjectFactory.resolvePackageItemExtension(_loc3_);
            }
            this._items.push(_loc3_);
            this._itemsById[_loc3_.id] = _loc3_;
            if(_loc3_.name != null)
            {
               this._itemsByName[_loc3_.name] = _loc3_;
            }
         }
         _loc12_ = this._reader.readResFile("hittest.bytes");
         if(_loc12_ != null)
         {
            while(Boolean(_loc12_.bytesAvailable))
            {
               _loc15_ = new PixelHitTestData();
               this._hitTestDatas[_loc12_.readUTF()] = _loc15_;
               _loc15_.load(_loc12_);
            }
         }
         var _loc13_:int = int(this._items.length);
         var _loc14_:int = 0;
         while(_loc14_ < _loc13_)
         {
            _loc3_ = this._items[_loc14_];
            if(_loc3_.type == PackageItemType.Font)
            {
               this.loadFont(_loc3_);
               _bitmapFonts[_loc3_.bitmapFont.id] = _loc3_.bitmapFont;
            }
            _loc14_++;
         }
      }
      
      public function loadAllImages() : void
      {
         var _loc3_:PackageItem = null;
         var _loc1_:int = int(this._items.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._items[_loc2_];
            if(!(_loc3_.type != PackageItemType.Image || _loc3_.image != null || Boolean(_loc3_.loading)))
            {
               this.loadImage(_loc3_);
            }
            _loc2_++;
         }
      }
      
      public function dispose() : void
      {
         var _loc3_:PackageItem = null;
         var _loc4_:BitmapData = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc1_:int = int(this._items.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._items[_loc2_];
            _loc4_ = _loc3_.image;
            if(_loc4_ != null)
            {
               _loc4_.dispose();
            }
            else if(_loc3_.frames != null)
            {
               _loc5_ = int(_loc3_.frames.length);
               _loc6_ = 0;
               while(_loc6_ < _loc5_)
               {
                  _loc4_ = _loc3_.frames[_loc6_].image;
                  if(_loc4_ != null)
                  {
                     _loc4_.dispose();
                  }
                  _loc6_++;
               }
            }
            else if(_loc3_.bitmapFont != null)
            {
               delete _bitmapFonts[_loc3_.bitmapFont.id];
               _loc3_.bitmapFont.dispose();
            }
            _loc2_++;
         }
      }
      
      public function get id() : String
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get customId() : String
      {
         return this._customId;
      }
      
      public function set customId(param1:String) : void
      {
         if(this._customId != null)
         {
            delete _instById[this._customId];
         }
         this._customId = param1;
         if(this._customId != null)
         {
            _instById[this._customId] = this;
         }
      }
      
      public function listResNames() : Array
      {
         var _loc2_:* = undefined;
         var _loc1_:Array = [];
         for(_loc2_ in this._itemsByName)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function createObject(param1:String, param2:Object = null, param3:Array = null) : GObject
      {
         var _loc4_:PackageItem = this._itemsByName[param1];
         if(Boolean(_loc4_))
         {
            return this.internalCreateObject(_loc4_,param2,param3);
         }
         return null;
      }
      
      internal function internalCreateObject(param1:PackageItem, param2:Object, param3:Array) : GObject
      {
         var _loc4_:GObject = null;
         if(param1.type == PackageItemType.Component)
         {
            if(param2 != null)
            {
               if(param2 is Class)
               {
                  _loc4_ = this.newInstance(param2,param3);
               }
               else
               {
                  _loc4_ = GObject(param2);
               }
            }
            else
            {
               _loc4_ = UIObjectFactory.newObject(param1);
            }
         }
         else
         {
            _loc4_ = UIObjectFactory.newObject(param1);
         }
         if(_loc4_ == null)
         {
            return null;
         }
         ++_constructing;
         _loc4_.packageItem = param1;
         _loc4_.constructFromResource();
         --_constructing;
         return _loc4_;
      }
      
      public function getItemById(param1:String) : PackageItem
      {
         return this._itemsById[param1];
      }
      
      public function getItemByName(param1:String) : PackageItem
      {
         return this._itemsByName[param1];
      }
      
      private function getXMLDesc(param1:String) : XML
      {
         var _loc2_:Boolean = Boolean(XML.ignoreWhitespace);
         XML.ignoreWhitespace = true;
         var _loc3_:XML = new XML(this._reader.readDescFile(param1));
         XML.ignoreWhitespace = _loc2_;
         return _loc3_;
      }
      
      public function getItemRaw(param1:PackageItem) : ByteArray
      {
         return this._reader.readResFile(param1.file);
      }
      
      public function getImage(param1:String) : BitmapData
      {
         var _loc2_:PackageItem = this._itemsByName[param1];
         if(Boolean(_loc2_))
         {
            return _loc2_.image;
         }
         return null;
      }
      
      public function getPixelHitTestData(param1:String) : PixelHitTestData
      {
         return this._hitTestDatas[param1];
      }
      
      public function getComponentData(param1:PackageItem) : XML
      {
         var _loc2_:XML = null;
         if(!param1.componentData)
         {
            _loc2_ = this.getXMLDesc(param1.id + ".xml");
            param1.componentData = _loc2_;
            this.loadComponentChildren(param1);
            this.translateComponent(param1);
         }
         return param1.componentData;
      }
      
      private function loadComponentChildren(param1:PackageItem) : void
      {
         var _loc3_:XMLList = null;
         var _loc4_:int = 0;
         var _loc5_:DisplayListItem = null;
         var _loc6_:int = 0;
         var _loc7_:XML = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:UIPackage = null;
         var _loc12_:PackageItem = null;
         var _loc2_:XML = param1.componentData.displayList[0];
         if(_loc2_ != null)
         {
            _loc3_ = _loc2_.elements();
            _loc4_ = _loc3_.length();
            param1.displayList = new Vector.<DisplayListItem>(_loc4_);
            _loc6_ = 0;
            while(_loc6_ < _loc4_)
            {
               _loc7_ = _loc3_[_loc6_];
               _loc8_ = _loc7_.name().localName;
               _loc9_ = _loc7_.@src;
               if(Boolean(_loc9_))
               {
                  _loc10_ = _loc7_.@pkg;
                  if(Boolean(_loc10_) && _loc10_ != param1.owner.id)
                  {
                     _loc11_ = UIPackage.getById(_loc10_);
                  }
                  else
                  {
                     _loc11_ = param1.owner;
                  }
                  _loc12_ = _loc11_ != null ? _loc11_.getItemById(_loc9_) : null;
                  if(_loc12_ != null)
                  {
                     _loc5_ = new DisplayListItem(_loc12_,null);
                  }
                  else
                  {
                     _loc5_ = new DisplayListItem(null,_loc8_);
                  }
               }
               else if(_loc8_ == "text" && _loc7_.@input == "true")
               {
                  _loc5_ = new DisplayListItem(null,"inputtext");
               }
               else if(_loc8_ == "list" && _loc7_.@treeView == "true")
               {
                  _loc5_ = new DisplayListItem(null,"tree");
               }
               else
               {
                  _loc5_ = new DisplayListItem(null,_loc8_);
               }
               _loc5_.desc = _loc7_;
               param1.displayList[_loc6_] = _loc5_;
               _loc6_++;
            }
         }
         else
         {
            param1.displayList = new Vector.<DisplayListItem>(0);
         }
      }
      
      private function translateComponent(param1:PackageItem) : void
      {
         var _loc4_:* = undefined;
         var _loc5_:XML = null;
         var _loc6_:XML = null;
         var _loc7_:int = 0;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc12_:Array = null;
         var _loc13_:XMLList = null;
         var _loc14_:XML = null;
         if(_stringsSource == null)
         {
            return;
         }
         var _loc2_:Object = _stringsSource[this.id + param1.id];
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:int = int(param1.displayList.length);
         var _loc8_:int = 0;
         while(_loc8_ < _loc3_)
         {
            _loc5_ = param1.displayList[_loc8_].desc;
            _loc9_ = _loc5_.name().localName;
            _loc10_ = _loc5_.@id;
            if(_loc5_.@tooltips.length() > 0)
            {
               _loc4_ = _loc2_[_loc10_ + "-tips"];
               if(_loc4_ != undefined)
               {
                  _loc5_.@tooltips = _loc4_;
               }
            }
            _loc6_ = _loc5_.gearText[0];
            if(Boolean(_loc6_))
            {
               _loc11_ = _loc6_.@values;
               if(Boolean(_loc11_))
               {
                  _loc12_ = _loc11_.split("|");
                  _loc7_ = 0;
                  while(_loc7_ < _loc12_.length)
                  {
                     _loc4_ = _loc2_[_loc10_ + "-texts_" + _loc7_];
                     if(_loc4_ != null)
                     {
                        _loc12_[_loc7_] = _loc4_;
                     }
                     _loc7_++;
                  }
                  _loc6_.@values = _loc12_.join("|");
               }
               _loc4_ = _loc2_[_loc10_ + "-texts_def"];
               if(_loc4_ != undefined)
               {
                  _loc6_["default"] = _loc4_;
               }
            }
            if(_loc9_ == "text" || _loc9_ == "richtext")
            {
               _loc4_ = _loc2_[_loc10_];
               if(_loc4_ != undefined)
               {
                  _loc5_.@text = _loc4_;
               }
               _loc4_ = _loc2_[_loc10_ + "-prompt"];
               if(_loc4_ != undefined)
               {
                  _loc5_.@prompt = _loc4_;
               }
            }
            else if(_loc9_ == "list")
            {
               _loc13_ = _loc5_.item;
               _loc7_ = 0;
               for each(_loc14_ in _loc13_)
               {
                  _loc4_ = _loc2_[_loc10_ + "-" + _loc7_];
                  if(_loc4_ != undefined)
                  {
                     _loc14_.@title = _loc4_;
                  }
                  _loc7_++;
               }
            }
            else if(_loc9_ == "component")
            {
               _loc6_ = _loc5_.Button[0];
               if(Boolean(_loc6_))
               {
                  _loc4_ = _loc2_[_loc10_];
                  if(_loc4_ != undefined)
                  {
                     _loc6_.@title = _loc4_;
                  }
                  _loc4_ = _loc2_[_loc10_ + "-0"];
                  if(_loc4_ != undefined)
                  {
                     _loc6_.@selectedTitle = _loc4_;
                  }
               }
               else
               {
                  _loc6_ = _loc5_.Label[0];
                  if(Boolean(_loc6_))
                  {
                     _loc4_ = _loc2_[_loc10_];
                     if(_loc4_ != undefined)
                     {
                        _loc6_.@title = _loc4_;
                     }
                     _loc4_ = _loc2_[_loc10_ + "-prompt"];
                     if(_loc4_ != undefined)
                     {
                        _loc6_.@prompt = _loc4_;
                     }
                  }
                  else
                  {
                     _loc6_ = _loc5_.ComboBox[0];
                     if(Boolean(_loc6_))
                     {
                        _loc4_ = _loc2_[_loc10_];
                        if(_loc4_ != undefined)
                        {
                           _loc6_.@title = _loc4_;
                        }
                        _loc13_ = _loc6_.item;
                        _loc7_ = 0;
                        for each(_loc14_ in _loc13_)
                        {
                           _loc4_ = _loc2_[_loc10_ + "-" + _loc7_];
                           if(_loc4_ != undefined)
                           {
                              _loc14_.@title = _loc4_;
                           }
                           _loc7_++;
                        }
                     }
                  }
               }
            }
            _loc8_++;
         }
      }
      
      public function getSound(param1:PackageItem) : Sound
      {
         if(!param1.loaded)
         {
            this.loadSound(param1);
         }
         return param1.sound;
      }
      
      public function addCallback(param1:String, param2:Function) : void
      {
         var _loc3_:PackageItem = this._itemsByName[param1];
         if(Boolean(_loc3_))
         {
            this.addItemCallback(_loc3_,param2);
         }
      }
      
      public function removeCallback(param1:String, param2:Function) : void
      {
         var _loc3_:PackageItem = this._itemsByName[param1];
         if(Boolean(_loc3_))
         {
            this.removeItemCallback(_loc3_,param2);
         }
      }
      
      public function addItemCallback(param1:PackageItem, param2:Function) : void
      {
         param1.lastVisitTime = getTimer();
         if(param1.type == PackageItemType.Image)
         {
            if(param1.loaded)
            {
               GTimers.inst.add(0,1,param2);
               return;
            }
            param1.addCallback(param2);
            if(Boolean(param1.loading))
            {
               return;
            }
            this.loadImage(param1);
         }
         else if(param1.type == PackageItemType.MovieClip)
         {
            if(param1.loaded)
            {
               GTimers.inst.add(0,1,param2);
               return;
            }
            param1.addCallback(param2);
            if(Boolean(param1.loading))
            {
               return;
            }
            this.loadMovieClip(param1);
         }
         else if(param1.type == PackageItemType.Swf)
         {
            param1.addCallback(param2);
            this.loadSwf(param1);
         }
         else if(param1.type == PackageItemType.Sound)
         {
            if(!param1.loaded)
            {
               this.loadSound(param1);
            }
            GTimers.inst.add(0,1,param2);
         }
      }
      
      public function removeItemCallback(param1:PackageItem, param2:Function) : void
      {
         param1.removeCallback(param2);
      }
      
      private function loadImage(param1:PackageItem) : void
      {
         var _loc2_:ByteArray = this._reader.readResFile(param1.file);
         if(_loc2_ == null)
         {
            param1.completeLoading();
            return;
         }
         var _loc3_:PackageItemLoader = new PackageItemLoader();
         _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.__imageLoaded);
         _loc3_.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.__imageLoaded);
         _loc3_.item = param1;
         param1.loading = 1;
         _loadingQueue.push(_loc3_);
         _loc3_.loadBytes(_loc2_);
      }
      
      private function __imageLoaded(param1:Event) : void
      {
         var _loc2_:PackageItemLoader = PackageItemLoader(LoaderInfo(param1.currentTarget).loader);
         var _loc3_:int = _loadingQueue.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         _loadingQueue.splice(_loc3_,1);
         var _loc4_:PackageItem = _loc2_.item;
         if(Boolean(_loc2_.content))
         {
            _loc4_.image = Bitmap(_loc2_.content).bitmapData;
         }
         _loc4_.completeLoading();
      }
      
      private function loadSwf(param1:PackageItem) : void
      {
         var _loc2_:ByteArray = this._reader.readResFile(param1.file);
         var _loc3_:PackageItemLoader = new PackageItemLoader();
         _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.__swfLoaded);
         var _loc4_:LoaderContext = new LoaderContext();
         _loc4_.allowCodeImport = true;
         _loc3_.loadBytes(_loc2_,_loc4_);
         _loc3_.item = param1;
         _loadingQueue.push(_loc3_);
      }
      
      private function __swfLoaded(param1:Event) : void
      {
         var _loc2_:PackageItemLoader = PackageItemLoader(LoaderInfo(param1.currentTarget).loader);
         var _loc3_:int = _loadingQueue.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         _loadingQueue.splice(_loc3_,1);
         var _loc4_:PackageItem = _loc2_.item;
         var _loc5_:Function = _loc4_.callbacks.pop();
         if(_loc5_ != null)
         {
            _loc5_(_loc2_.content);
         }
      }
      
      private function loadMovieClip(param1:PackageItem) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc8_:Frame = null;
         var _loc9_:XML = null;
         var _loc10_:ByteArray = null;
         var _loc11_:FrameLoader = null;
         var _loc2_:XML = this.getXMLDesc(param1.id + ".xml");
         _loc3_ = _loc2_.@interval;
         if(_loc3_ != null)
         {
            param1.interval = parseInt(_loc3_);
         }
         _loc3_ = _loc2_.@swing;
         if(_loc3_ != null)
         {
            param1.swing = _loc3_ == "true";
         }
         _loc3_ = _loc2_.@repeatDelay;
         if(_loc3_ != null)
         {
            param1.repeatDelay = parseInt(_loc3_);
         }
         var _loc5_:int = parseInt(_loc2_.@frameCount);
         param1.frames = new Vector.<Frame>(_loc5_);
         var _loc6_:XMLList = _loc2_.frames.elements();
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_)
         {
            _loc8_ = new Frame();
            _loc9_ = _loc6_[_loc7_];
            _loc3_ = _loc9_.@rect;
            _loc4_ = _loc3_.split(",");
            _loc8_.rect = new Rectangle(parseInt(_loc4_[0]),parseInt(_loc4_[1]),parseInt(_loc4_[2]),parseInt(_loc4_[3]));
            _loc3_ = _loc9_.@addDelay;
            _loc8_.addDelay = parseInt(_loc3_);
            param1.frames[_loc7_] = _loc8_;
            if(_loc8_.rect.width != 0)
            {
               _loc3_ = _loc9_.@sprite;
               if(Boolean(_loc3_))
               {
                  _loc3_ = param1.id + "_" + _loc3_ + ".png";
               }
               else
               {
                  _loc3_ = param1.id + "_" + _loc7_ + ".png";
               }
               _loc10_ = this._reader.readResFile(_loc3_);
               if(Boolean(_loc10_))
               {
                  _loc11_ = new FrameLoader();
                  _loc11_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.__frameLoaded);
                  _loc11_.loadBytes(_loc10_);
                  _loc11_.item = param1;
                  _loc11_.frame = _loc8_;
                  _loadingQueue.push(_loc11_);
                  ++param1.loading;
               }
               else
               {
                  _loc8_.rect.setEmpty();
               }
            }
            _loc7_++;
         }
      }
      
      private function __frameLoaded(param1:Event) : void
      {
         var _loc2_:FrameLoader = FrameLoader(param1.currentTarget.loader);
         var _loc3_:int = _loadingQueue.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         _loadingQueue.splice(_loc3_,1);
         var _loc4_:PackageItem = _loc2_.item;
         var _loc5_:Frame = _loc2_.frame;
         _loc5_.image = Bitmap(_loc2_.content).bitmapData;
         --_loc4_.loading;
         if(_loc4_.loading == 0)
         {
            _loc4_.completeLoading();
         }
      }
      
      private function loadSound(param1:PackageItem) : void
      {
         var _loc2_:Sound = new Sound();
         var _loc3_:ByteArray = this._reader.readResFile(param1.file);
         _loc2_.loadCompressedDataFromByteArray(_loc3_,_loc3_.length);
         param1.sound = _loc2_;
         param1.loaded = true;
      }
      
      private function loadFont(param1:PackageItem) : void
      {
         var _loc6_:int = 0;
         var _loc14_:Array = null;
         var _loc15_:int = 0;
         var _loc16_:Array = null;
         var _loc17_:BMGlyph = null;
         var _loc18_:PackageItem = null;
         var _loc19_:ByteArray = null;
         var _loc20_:PackageItemLoader = null;
         var _loc2_:BitmapFont = new BitmapFont();
         _loc2_.id = "ui://" + this.id + param1.id;
         var _loc3_:String = this._reader.readDescFile(param1.id + ".fnt");
         var _loc4_:Array = _loc3_.split("\n");
         var _loc5_:int = int(_loc4_.length);
         var _loc7_:Object = {};
         var _loc8_:Boolean = false;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Boolean = false;
         var _loc12_:Boolean = false;
         var _loc13_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < _loc5_)
         {
            _loc3_ = _loc4_[_loc6_];
            if(_loc3_.length != 0)
            {
               _loc3_ = ToolSet.trim(_loc3_);
               _loc14_ = _loc3_.split(" ");
               _loc15_ = 1;
               while(_loc15_ < _loc14_.length)
               {
                  _loc16_ = _loc14_[_loc15_].split("=");
                  _loc7_[_loc16_[0]] = _loc16_[1];
                  _loc15_++;
               }
               _loc3_ = _loc14_[0];
               if(_loc3_ == "char")
               {
                  _loc17_ = new BMGlyph();
                  _loc17_.x = _loc7_.x;
                  _loc17_.y = _loc7_.y;
                  _loc17_.offsetX = _loc7_.xoffset;
                  _loc17_.offsetY = _loc7_.yoffset;
                  _loc17_.width = _loc7_.width;
                  _loc17_.height = _loc7_.height;
                  _loc17_.advance = _loc7_.xadvance;
                  _loc17_.channel = _loc2_.translateChannel(_loc7_.chnl);
                  if(!_loc8_)
                  {
                     if(Boolean(_loc7_.img))
                     {
                        _loc18_ = this._itemsById[_loc7_.img];
                        if(_loc18_ != null)
                        {
                           _loc18_ = _loc18_.getBranch();
                           _loc17_.width = _loc18_.width;
                           _loc17_.height = _loc18_.height;
                           _loc18_ = _loc18_.getHighResolution();
                           _loc17_.imageItem = _loc18_;
                           this.loadImage(_loc18_);
                        }
                     }
                  }
                  if(_loc8_)
                  {
                     _loc17_.lineHeight = _loc13_;
                  }
                  else
                  {
                     if(_loc17_.advance == 0)
                     {
                        if(_loc10_ == 0)
                        {
                           _loc17_.advance = _loc17_.offsetX + _loc17_.width;
                        }
                        else
                        {
                           _loc17_.advance = _loc10_;
                        }
                     }
                     _loc17_.lineHeight = _loc17_.offsetY < 0 ? _loc17_.height : int(_loc17_.offsetY + _loc17_.height);
                     if(_loc9_ > 0 && _loc17_.lineHeight < _loc9_)
                     {
                        _loc17_.lineHeight = _loc9_;
                     }
                  }
                  _loc2_.glyphs[String.fromCharCode(_loc7_.id)] = _loc17_;
               }
               else if(_loc3_ == "info")
               {
                  _loc8_ = _loc7_.face != null;
                  _loc12_ = _loc8_;
                  _loc9_ = int(_loc7_.size);
                  _loc11_ = _loc7_.resizable == "true";
                  if(_loc7_.colored != undefined)
                  {
                     _loc12_ = _loc7_.colored == "true";
                  }
                  if(_loc8_)
                  {
                     _loc19_ = this._reader.readResFile(param1.id + ".png");
                     _loc20_ = new PackageItemLoader();
                     _loc20_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.__fontAtlasLoaded);
                     _loc20_.loadBytes(_loc19_);
                     _loc20_.item = param1;
                     _loadingQueue.push(_loc20_);
                  }
               }
               else if(_loc3_ == "common")
               {
                  _loc13_ = int(_loc7_.lineHeight);
                  if(_loc9_ == 0)
                  {
                     _loc9_ = _loc13_;
                  }
                  else if(_loc13_ == 0)
                  {
                     _loc13_ = _loc9_;
                  }
                  _loc10_ = int(_loc7_.xadvance);
               }
            }
            _loc6_++;
         }
         if(_loc9_ == 0 && Boolean(_loc17_))
         {
            _loc9_ = _loc17_.height;
         }
         _loc2_.ttf = _loc8_;
         _loc2_.size = _loc9_;
         _loc2_.resizable = _loc11_;
         _loc2_.colored = _loc12_;
         param1.bitmapFont = _loc2_;
      }
      
      private function __fontAtlasLoaded(param1:Event) : void
      {
         var _loc2_:PackageItemLoader = PackageItemLoader(LoaderInfo(param1.currentTarget).loader);
         var _loc3_:int = _loadingQueue.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         _loadingQueue.splice(_loc3_,1);
         var _loc4_:PackageItem = _loc2_.item;
         _loc4_.bitmapFont.atlas = Bitmap(_loc2_.content).bitmapData;
      }
      
      private function newInstance(param1:Object, param2:Array) : *
      {
         if(!param2 || param2.length == 0)
         {
            return new param1();
         }
         if(param2.length == 1)
         {
            return new param1(param2[0]);
         }
         if(param2.length == 2)
         {
            return new param1(param2[0],param2[1]);
         }
         if(param2.length == 3)
         {
            return new param1(param2[0],param2[1],param2[2]);
         }
         if(param2.length == 4)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3]);
         }
         if(param2.length == 5)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3],param2[4]);
         }
         if(param2.length == 6)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3],param2[4],param2[5]);
         }
         if(param2.length == 7)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3],param2[4],param2[5],param2[6]);
         }
         if(param2.length == 8)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3],param2[4],param2[5],param2[6],param2[7]);
         }
         if(param2.length == 9)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3],param2[4],param2[5],param2[6],param2[7],param2[8]);
         }
         if(param2.length == 10)
         {
            return new param1(param2[0],param2[1],param2[2],param2[3],param2[4],param2[5],param2[6],param2[7],param2[8],param2[9]);
         }
         return null;
      }
   }
}

import com.fairygui.PackageItem;
import com.fairygui.display.Frame;
import flash.display.Loader;

class PackageItemLoader extends Loader
{
   
   public var item:PackageItem;
   
   public function PackageItemLoader()
   {
      super();
   }
}

class FrameLoader extends Loader
{
   
   public var item:PackageItem;
   
   public var frame:Frame;
   
   public function FrameLoader()
   {
      super();
   }
}
