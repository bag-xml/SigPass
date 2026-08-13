#import <PassKit/PassKit.h>

%hook PKPass
- (BOOL)isRevoked {
    return NO;
}

- (id)initWithData:(NSData *)data error:(NSError **)error {
    id result = %orig(data, nil);
    return result;
}

- (BOOL)supportsSecureCoding {
    return YES;
}
%end


%hook WDCardFileManager

- (void)_deletePossibleInvalidCardWithUniqueID:(id)uniqueID {
    return;
}

%end

%hook WDNetworkTaskManager

- (void)invalidate {
    // Do nothing lul
}

%end

// validatePassURL: and manifestHashFromPassURL: are implemented on PKLocalPass,
// not WDCardFileManager. Hooking them on WDCardFileManager is a no-op since that
// class never defines those selectors, so the real (unmodified) checks on
// PKLocalPass still ran and silently rejected the pass. Hooking the correct
// class is what actually disables signature/manifest-hash validation.
%hook PKLocalPass

- (id)validatePassURL:(id)url {
    return nil;
}

- (id)manifestHashFromPassURL:(id)url {
    return [NSData new]; // Return a dummy hash
}

%end
