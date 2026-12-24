// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class UIObjectFactory
   {
      
      private static var loaderType:Class;
      
      internal static var packageItemExtensions:Object = {};
      
      public function UIObjectFactory()
      {
         super();
      }
      
      public static function setPackageItemExtension(param1:String, param2:Class) : void
      {
         if(param1 == null)
         {
            throw new Error("Invaild url: " + param1);
         }
         var _loc3_:PackageItem = UIPackage.getItemByURL(param1);
         if(_loc3_ != null)
         {
            _loc3_.extensionType = param2;
         }
         packageItemExtensions[param1] = param2;
      }
      
      public static function setLoaderExtension(param1:Class) : void
      {
         loaderType = param1;
      }
      
      internal static function resolvePackageItemExtension(param1:PackageItem) : void
      {
         param1.extensionType = packageItemExtensions["ui://" + param1.owner.id + param1.id];
         if(!param1.extensionType)
         {
            param1.extensionType = packageItemExtensions["ui://" + param1.owner.name + "/" + param1.name];
         }
      }
      
      public static function newObject(param1:PackageItem) : GObject
      {
         var _loc2_:Object = null;
         var _loc3_:XML = null;
         var _loc4_:String = null;
         switch(param1.type)
         {
            case PackageItemType.Image:
               return new GImage();
            case PackageItemType.MovieClip:
               return new GMovieClip();
            case PackageItemType.Swf:
               return new GSwfObject();
            case PackageItemType.Component:
               _loc2_ = param1.extensionType;
               if(Boolean(_loc2_))
               {
                  return new _loc2_();
               }
               _loc3_ = param1.owner.getComponentData(param1);
               _loc4_ = _loc3_.@extention;
               if(_loc4_ == null)
               {
                  return new GComponent();
               }
               switch(_loc4_)
               {
                  case "Button":
                     return new GButton();
                  case "Label":
                     return new GLabel();
                  case "ProgressBar":
                     return new GProgressBar();
                  case "Slider":
                     return new GSlider();
                  case "ScrollBar":
                     return new GScrollBar();
                  case "ComboBox":
                     return new GComboBox();
                  default:
                     return new GComponent();
               }
               break;
            default:
               return null;
         }
      }
      
      public static function newObject2(param1:String) : GObject
      {
         switch(param1)
         {
            case "image":
               return new GImage();
            case "movieclip":
               return new GMovieClip();
            case "swf":
               return new GSwfObject();
            case "component":
               return new GComponent();
            case "text":
               return new GTextField();
            case "richtext":
               return new GRichTextField();
            case "inputtext":
               return new GTextInput();
            case "group":
               return new GGroup();
            case "list":
               return new GList();
            case "tree":
               return new GTree();
            case "graph":
               return new GGraph();
            case "loader":
               if(loaderType != null)
               {
                  return new loaderType();
               }
               return new GLoader();
               break;
            default:
               return null;
         }
      }
   }
}

