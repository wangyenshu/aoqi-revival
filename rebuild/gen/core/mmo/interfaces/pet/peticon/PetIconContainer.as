// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.interfaces.pet.peticon
{
   import com.adobe.utils.StringUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.Loading;
   import mmo.common.icon.PetMarkIcon;
   import mmo.common.utils.dt.BitmapDataWrapper;
   import mmo.common.utils.dt.Cache;
   import mmo.common.utils.dt.easyview.BitmapMovieClip;
   import mmo.common.utils.dt.logicstructs.CacheDomain;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SpineLoader;
   import mmo.loader.error.InspectorErrorLog;
   import mmo.loader.error.InspectorErrorWatch;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;

   public class PetIconContainer extends Sprite implements IDispose
   {
      public function PetIconContainer(param1:int, param2:int, param3:Number, param4:Number, param5:Boolean = true, param6:Boolean = false, param7:Object = 1, param8:Object = null, param9:Boolean = true, param10:Cache = null, param11:Boolean = true, param12:* = false)
      {
         super();
      }
      public function startLoad() : void
      {
         
      }
      public function playAction(param1:int) : Boolean
      {
         return false;
      }
      public function play() : void
      {
         
      }
      public function stop() : void
      {
         
      }
      public function get isSpine() : Boolean
      {
         return false;
      }
      public function dispose() : void
      {
         
      }
      public function flipHorizontal(param1:* = -1) : void
      {
         
      }
   }
}
