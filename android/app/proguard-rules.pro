# Keep WorkDatabase_Impl and RoomDatabase subclasses used by google_mobile_ads (play-services-ads)
# Prevents R8 release-mode startup crash in androidx.startup.InitializationProvider (googleads-mobile-flutter#1532)
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
-keep class * extends androidx.room.RoomDatabase
