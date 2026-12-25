// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
// REVIVAL: patched (tools/data/core-patches.json): a shell of the live loader's domains, filled in where the later panels need it: SceneDomain.domain is the game's own domain and getActAutoDomain a new child of it (AQPanel, AQGComponent, the warehouse, threw on the shell's null).
package mmo.loader
{
   import com.adobe.utils.StringUtil;
   import com.greensock.TweenLite;
   import flash.events.TimerEvent;
   import flash.system.ApplicationDomain;
   import flash.system.System;
   import flash.utils.Timer;
   import mmo.loader.layer.LayerManager;

   public class SceneDomain
   {
      private static var __revival_one:SceneDomain;
      private static var __revival_domain:CompactDomain;
      public function SceneDomain()
      {
         
      }
      public static function get instance() : SceneDomain
      {
         if(__revival_one == null)
         {
            __revival_one = new SceneDomain();
         }
         return __revival_one;
      }
      public static function get domain() : CompactDomain
      {
         if(__revival_domain == null)
         {
            __revival_domain = new CompactDomain(ApplicationDomain.currentDomain);
         }
         return __revival_domain;
      }
      public static function release() : void
      {
         
      }
      public static function regReleaseFun(param1:Function) : void
      {
         
      }
      public static function regPanelClosedFun(param1:Function) : void
      {
         
      }
      public function hasShowingForActivity(param1:String, param2:String) : Boolean
      {
         return false;
      }
      public function releaseActivityDomains(param1:String) : void
      {
         
      }
      public function trackPanelClass(param1:String, param2:Boolean) : void
      {
         
      }
      public function getActAutoDomain(param1:String, param2:Array = null, param3:Boolean = true, param4:Boolean = false, param5:String = "") : CompactDomain
      {
         return new CompactDomain(new ApplicationDomain(ApplicationDomain.currentDomain));
      }
      public function tryAddUrlCounter(param1:String, param2:String = "") : void
      {
         
      }
      public function tryReduceUrlCounter(param1:String, param2:String = "") : void
      {
         
      }
      public function checkAddOwnerByDomainC(param1:CompactDomain, param2:String) : void
      {
         
      }
      public function checkAddOwnerByDomain(param1:ApplicationDomain, param2:String) : void
      {
         
      }
      public function getActMovieDomain() : CompactDomain
      {
         return new CompactDomain(new ApplicationDomain(ApplicationDomain.currentDomain));
      }
      public function resetWindowLayerState(param1:Boolean) : void
      {
         
      }
   }
}
